<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>CareSuite - Smart Healthcare Management Platform</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">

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
            
            /* Animation Variables */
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

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--background-color);
            color: var(--text-color);
            transition: background-color 0.5s ease, color 0.5s ease;
            line-height: 1.6;
            overflow-x: hidden;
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

        /* Compact Navigation */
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

        /* Logo Section */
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

        /* Navigation Actions */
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

        /* Mobile Menu Button */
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

        /* Scrolled State */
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

        /* Animation styles */
        .fade-in {
            opacity: 0;
            transform: translateY(20px);
            transition: opacity 0.6s ease, transform 0.6s ease;
        }
        
        .fade-in.visible {
            opacity: 1;
            transform: translateY(0);
        }
        
        .slide-in-left {
            opacity: 0;
            transform: translateX(-30px);
            transition: opacity 0.8s ease, transform 0.8s ease;
        }
        
        .slide-in-left.visible {
            opacity: 1;
            transform: translateX(0);
        }
        
        .slide-in-right {
            opacity: 0;
            transform: translateX(30px);
            transition: opacity 0.8s ease, transform 0.8s ease;
        }
        
        .slide-in-right.visible {
            opacity: 1;
            transform: translateX(0);
        }
        
        .scale-in {
            opacity: 0;
            transform: scale(0.9);
            transition: opacity 0.6s ease, transform 0.6s ease;
        }
        
        .scale-in.visible {
            opacity: 1;
            transform: scale(1);
        }
        
        .pulse {
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0% {
                box-shadow: 0 0 0 0 rgba(103, 151, 53, 0.4);
            }
            70% {
                box-shadow: 0 0 0 10px rgba(103, 151, 53, 0);
            }
            100% {
                box-shadow: 0 0 0 0 rgba(103, 151, 53, 0);
            }
        }
        
        .floating {
            animation: floating 3s ease-in-out infinite;
        }
        
        @keyframes floating {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(-10px);
            }
        }
        
        .hover-lift {
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        
        .hover-lift:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1) !important;
        }

        .btn-primary-green,
        .btn-outline-green {
            border-radius: 30px;
            padding: 0.45rem 1.4rem;
            font-size: 0.9rem;
            font-weight: 500;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .btn-primary-green {
            background-color: #679735;
            border-color: #679735;
            color: #fff;
        }

        .btn-primary-green:hover {
            background-color: #5a8530;
            border-color: #5a8530;
            transform: translateY(-2px);
        }

        .btn-outline-green {
            color: #679735;
            border-color: #679735;
            background-color: transparent;
        }

        .btn-outline-green:hover {
            background-color: #679735;
            color: #fff;
            transform: translateY(-2px);
        }

        .counter {
            font-size: 2.5rem;
            font-weight: 700;
            color: #679735;
        }
        
        .counter-up {
            opacity: 0;
            transform: translateY(20px);
            transition: opacity 0.6s ease, transform 0.6s ease;
        }
        
        .counter-up.visible {
            opacity: 1;
            transform: translateY(0);
        }

        .hero {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 80px 6%;
            background: #f9fbfc;
            gap: 40px;
            opacity: 0;
            transform: translateY(20px);
            animation: fadeInUp 1s ease forwards;
        }

        @keyframes fadeInUp {
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hero-content {
            max-width: 50%;
        }

        .hero-content .tag {
            letter-spacing: 2px;
            font-size: 14px;
            color: #8a9aa9;
            font-weight: 600;
            opacity: 0;
            animation: fadeIn 1s ease 0.3s forwards;
        }

        @keyframes fadeIn {
            to { opacity: 1; }
        }

        .hero-content h1 {
            font-size: 48px;
            font-weight: 800;
            line-height: 1.2;
            margin: 15px 0;
            opacity: 0;
            transform: translateY(20px);
            animation: slideUp 1s ease 0.5s forwards;
        }

        @keyframes slideUp {
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        .hero-content p {
            font-size: 18px;
            color: #5f6f81;
            line-height: 1.6;
            margin-bottom: 30px;
            opacity: 0;
            animation: fadeIn 1s ease 0.7s forwards;
        }

        .hero-actions {
            display: flex;
            align-items: center;
            gap: 20px;
            opacity: 0;
            animation: fadeIn 1s ease 0.9s forwards;
        }

        .btn-primary {
            background: #6ca83f;
            color: #fff;
            padding: 14px 28px;
            border-radius: 30px;
            text-decoration: none;
            font-weight: 600;
            transition: all 0.3s ease;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(108, 168, 63, 0.3);
        }

        .note {
            font-size: 14px;
            color: #8a9aa9;
        }

        .hero-image {
            flex: 1;
            display: flex;
            justify-content: flex-end;
        }

        .hero-image img {
            width: 100%;
            max-width: 520px;
            height: auto;
            border-radius: 10px;
            opacity: 0;
            transform: translateX(30px) rotate(3deg);
            animation: slideInRight 1s ease 0.5s forwards;
        }

        @keyframes slideInRight {
            to {
                opacity: 1;
                transform: translateX(0) rotate(0);
            }
        }

        .section {
            padding: 2.8rem 0;
        }

        .section-title-sm {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1.4px;
            color: #8a94a6;
            font-weight: 600;
            margin-bottom: 0.2rem;
        }

        .section-title {
            font-size: 1.3rem;
            font-weight: 700;
            margin-bottom: 0.4rem;
        }

        .section-subtitle {
            color: #5f6b7b;
            font-size: 0.9rem;
        }

        .card-feature {
            border-radius: 8px;
            border: none;
            background: #e7f7e9;
            padding: 1rem 1.1rem;
            height: 100%;
            transition: all 0.3s ease;
        }

        .card-feature:hover {
            background: #d4f1d7;
            transform: translateY(-5px);
        }

        .bg-light {
            background-color: #f8f9fa !important;
        }

        .timeline-step {
            position: relative;
            padding-left: 2.5rem;
            margin-bottom: 1.8rem;
            transition: all 0.3s ease;
        }

        .timeline-step:hover {
            padding-left: 3rem;
        }

        .timeline-step::before {
            content: '';
            position: absolute;
            left: 12px;
            top: 2px;
            width: 2px;
            height: 100%;
            background: #dde4f0;
        }

        .timeline-icon {
            position: absolute;
            left: 0;
            top: 0;
            width: 24px;
            height: 24px;
            background: #e7f7e9;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.75rem;
            color: #679735;
            font-weight: 700;
            transition: all 0.3s ease;
        }

        .timeline-step:hover .timeline-icon {
            background: #679735;
            color: white;
            transform: scale(1.2);
        }

        .tab-pills .nav-link {
            border-radius: 20px;
            font-size: 0.8rem;
            padding: 0.35rem 1.1rem;
            color: #4b5665;
            border: 1px solid transparent;
            transition: all 0.3s ease;
        }

        .tab-pills .nav-link.active {
            background-color: #679735;
            color: #fff;
            transform: scale(1.05);
        }

        .feature-grid-icon {
            width: 40px;
            height: 40px;
            border-radius: 12px;
            background-color: #e7f7e9;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #679735;
            font-size: 1.1rem;
            flex-shrink: 0;
            transition: all 0.3s ease;
        }

        .feature-grid-item:hover .feature-grid-icon {
            background-color: #679735;
            color: white;
            transform: rotate(15deg) scale(1.1);
        }

        .pill-stat {
            font-size: 0.7rem;
            border-radius: 999px;
            padding: 0.18rem 0.55rem;
            background: #e7f7e9;
            color: #2d8d39;
            font-weight: 500;
            display: inline-block;
        }

        .security-card {
            border-radius: 10px;
            background: #e7f7e9;
            padding: 1rem;
            font-size: 0.8rem;
            transition: all 0.3s ease;
        }

        .security-card:hover {
            background: #d4f1d7;
            transform: translateY(-3px);
        }

        .benefit-item {
            display: flex;
            align-items: flex-start;
            gap: 0.6rem;
            margin-bottom: 0.6rem;
            transition: all 0.3s ease;
        }

        .benefit-item:hover {
            transform: translateX(5px);
        }

        .benefit-icon {
            width: 20px;
            height: 20px;
            border-radius: 50%;
            background: #e7f7e9;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            color: #679735;
            font-size: 0.75rem;
            flex-shrink: 0;
            transition: all 0.3s ease;
        }

        .benefit-item:hover .benefit-icon {
            background: #679735;
            color: white;
            transform: scale(1.2) rotate(15deg);
        }

        /* Updated CTA Section with Background Image using img tag */
/* Updated CTA Section with Background Image using img tag */
.cta-section {
    padding: 2.4rem 0 2.6rem;
    position: relative;
    overflow: hidden;
}

.cta-bg-img {
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    object-fit: cover;
    z-index: 0;
}

/* Dark mode overlay */
.dark-mode .cta-section::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0, 0, 0, 0.7);
    z-index: 1;
}

/* Light mode overlay */
.light-mode .cta-section::before {
    content: '';
    position: absolute;
    top: 0;
    left: 0;
    width: 100%;
    height: 100%;
    background: rgba(0, 0, 0, 0.5);
    z-index: 1;
}

.cta-section .container {
    position: relative;
    z-index: 2;
}

.cta-card {
    background: rgba(255, 255, 255, 0.95);
    border-radius: 12px;
    padding: 1.7rem 1.8rem;
    box-shadow: 0 8px 18px rgba(14, 30, 59, 0.08);
    transition: all 0.5s ease;
}

.dark-mode .cta-card {
    background: rgba(31, 41, 55, 0.95);
}

.cta-card:hover {
    transform: translateY(-5px);
    box-shadow: 0 15px 30px rgba(14, 30, 59, 0.15);
}

.badge-soft-green {
    background: #e7f7e9;
    color: #2d8d39;
    border-radius: 999px;
    font-size: 0.7rem;
    padding: 0.2rem 0.65rem;
    font-weight: 500;
    text-transform: uppercase;
    letter-spacing: 0.06em;
    display: inline-block;
}
        .badge-soft-green {
            background: #e7f7e9;
            color: #2d8d39;
            border-radius: 999px;
            font-size: 0.7rem;
            padding: 0.2rem 0.65rem;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.06em;
            display: inline-block;
        }

        /* Progress indicator */
        .scroll-progress {
            position: fixed;
            top: 0;
            left: 0;
            width: 0%;
            height: 3px;
            background: #679735;
            z-index: 1000;
            transition: width 0.1s ease;
        }

        /* Back to top button */
        .back-to-top {
            position: fixed;
            bottom: 90px;
            right: 30px;
            width: 50px;
            height: 50px;
            background: #679735;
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
            box-shadow: 0 4px 15px rgba(103, 151, 53, 0.3);
        }

        .back-to-top.show {
            opacity: 1;
            transform: translateY(0);
        }

        .back-to-top:hover {
            background: #5a8530;
            transform: translateY(-5px);
        }

        /* Typewriter effect */
        .typewriter {
            display: inline-block;
            overflow: hidden;
            border-right: 2px solid #679735;
            white-space: nowrap;
            animation: typing 3.5s steps(40, end), blink-caret 0.75s step-end infinite;
        }

        @keyframes typing {
            from { width: 0 }
            to { width: 100% }
        }

        @keyframes blink-caret {
            from, to { border-color: transparent }
            50% { border-color: #679735; }
        }

        @media (max-width: 991.98px) {
            .hero {
                flex-direction: column;
                text-align: center;
                padding: 40px 20px;
            }
            .hero-content {
                max-width: 100%;
            }
            .hero-content h1 {
                font-size: 36px;
            }
            .hero-actions {
                justify-content: center;
            }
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
                        <a href="index.jsp" class="nav-link active">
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
                    <a href="index.jsp" class="mobile-nav-link active">
                        <span class="material-icons-outlined">home</span>
                        Home
                    </a>
                    <a href="features.jsp" class="mobile-nav-link">
                        <span class="material-icons-outlined">featured_play_list</span>
                        Features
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

    <!-- HERO -->
    <section class="hero">
        <div class="hero-content">
            <span class="tag">SMART HEALTHCARE</span>
            <h1 class="typewriter">Smart Healthcare<br>Management Platform</h1>
            <p>
                CareSuite is an end-to-end platform for managing hospital operations,
                staff workflows, and patient journeys.
            </p>

            <div class="hero-actions">
                <a href="#" class="btn-primary hover-lift">Start Free Trial</a>
                <span class="note">No credit card required • Cancel anytime</span>
            </div>
        </div>

        <div class="hero-image">
            <img src="uploads/fea_2.png" alt="Healthcare Platform" class="floating">
        </div>
    </section>

    <!-- ONLINE APPOINTMENT MANAGEMENT -->
    <section class="section" id="features">
        <div class="container">
            <div class="text-center mb-4 fade-in">
                <div class="section-title-sm">Smart Frontdesk</div>
                <h2 class="section-title">Online Appointment Management</h2>
                <p class="section-subtitle mx-auto" style="max-width: 540px;">
                    Offer patients a seamless digital experience from first booking to
                    follow‑up visits. Configure smart slots, automate reminders, and
                    keep waiting rooms flowing smoothly.
                </p>
            </div>

            <div class="row g-3">
                <div class="col-md-4">
                    <div class="card-feature fade-in hover-lift">
                        <h6>Self‑Service Scheduling</h6>
                        <p>Patients can book, reschedule, and cancel appointments online,
                           directly from your website or patient app, 24/7.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card-feature fade-in hover-lift" style="animation-delay: 0.2s;">
                        <h6>Advanced Slot Controls</h6>
                        <p>Define provider availability, buffer times, appointment types,
                           and visit durations with fine‑grained rules.</p>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="card-feature fade-in hover-lift" style="animation-delay: 0.4s;">
                        <h6>Smart Notifications</h6>
                        <p>Automated SMS/email reminders reduce no‑shows and keep both
                           patients and staff in sync.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- HOSPITAL MANAGEMENT SYSTEM -->
    <section class="section bg-light">
        <div class="container">
            <div class="row align-items-center gy-4">
                <div class="col-lg-6 slide-in-left">
                    <div class="section-title-sm">Operational Excellence</div>
                    <h2 class="section-title mb-2">Hospital Management System</h2>
                    <p class="section-subtitle mb-3">
                        Run your facility from a single, integrated dashboard. Centralize
                        admissions, beds, billing, and inventory while keeping every
                        department aligned.
                    </p>

                    <div class="row g-3 mt-2">
                        <div class="col-sm-6">
                            <div class="mini-card hover-lift">
                                <h6>Admissions & Bed Management</h6>
                                <p>Track admissions, discharges, and transfers with real‑time
                                   bed‑occupancy views.</p>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="mini-card hover-lift">
                                <h6>Billing & Packages</h6>
                                <p>Configure tariffs, service bundles, and insurance plans
                                   with transparent billing rules.</p>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="mini-card hover-lift">
                                <h6>Inventory & Pharmacy</h6>
                                <p>Maintain stock levels, purchase orders, and consumption
                                   logs across units.</p>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="mini-card hover-lift">
                                <h6>Reporting & Analytics</h6>
                                <p>Track utilisation, revenue, and clinical KPIs with
                                   configurable dashboards.</p>
                            </div>
                        </div>
                    </div>

                </div>
                <div class="col-lg-6 text-center slide-in-right">
                    <img src="uploads/fea_3.png"
                         alt="Hospital team using CareSuite"
                         class="img-fluid hover-lift">
                </div>
            </div>
        </div>
    </section>

    <!-- DOCTOR & STAFF WORKFLOW -->
    <section class="section" id="workflow">
        <div class="container">
            <div class="row align-items-center gy-4">
                <div class="col-lg-6 order-2 order-lg-1 slide-in-left">
                    <div class="section-title-sm">Operational Workflows</div>
                    <h2 class="section-title mb-2">Doctor &amp; Staff Workflow Management</h2>
                    <p class="section-subtitle mb-4">
                        Tailor interfaces for doctors, nurses, and frontdesk teams.
                        Streamline visits, follow‑ups, and tasks to remove friction
                        from everyday work.
                    </p>

                    <ul class="nav nav-pills mb-3 tab-pills" role="tablist">
                        <li class="nav-item" role="presentation">
                            <button class="nav-link active" data-bs-toggle="pill" data-bs-target="#tab-doctor"
                                    type="button" role="tab">Doctor</button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-nurse"
                                    type="button" role="tab">Nurse</button>
                        </li>
                        <li class="nav-item" role="presentation">
                            <button class="nav-link" data-bs-toggle="pill" data-bs-target="#tab-frontdesk"
                                    type="button" role="tab">Reception</button>
                        </li>
                    </ul>

                    <div class="tab-content">
                        <!-- Doctor tab -->
                        <div class="tab-pane fade show active" id="tab-doctor" role="tabpanel">
                            <div class="timeline-step">
                                <div class="timeline-icon">1</div>
                                <div class="timeline-title">Manage Appointments & Queue</div>
                                <div class="timeline-text">
                                    Providers get a real‑time view of their schedule,
                                    waiting room, and tele‑consults in a single queue.
                                </div>
                            </div>

                            <div class="timeline-step">
                                <div class="timeline-icon">2</div>
                                <div class="timeline-title">Manage e‑Prescriptions</div>
                                <div class="timeline-text">
                                    Generate digital prescriptions with templates,
                                    dosage libraries, and integrated drug‑interaction checks.
                                </div>
                            </div>

                            <div class="timeline-step mb-0">
                                <div class="timeline-icon">3</div>
                                <div class="timeline-title">Finalize Consultation</div>
                                <div class="timeline-text">
                                    Close visits with follow‑up plans, investigations,
                                    and notes automatically synced to EMRs.
                                </div>
                            </div>
                        </div>

                        <!-- Nurse tab -->
                        <div class="tab-pane fade" id="tab-nurse" role="tabpanel">
                            <div class="timeline-step">
                                <div class="timeline-icon">1</div>
                                <div class="timeline-title">Vitals & Intake</div>
                                <div class="timeline-text">
                                    Capture vitals, triage details, and nursing notes
                                    directly against each encounter.
                                </div>
                            </div>
                            <div class="timeline-step">
                                <div class="timeline-icon">2</div>
                                <div class="timeline-title">Medication & Task Lists</div>
                                <div class="timeline-text">
                                    View medication schedules, injections, and daily tasks
                                    with alerts for due items.
                                </div>
                            </div>
                            <div class="timeline-step mb-0">
                                <div class="timeline-icon">3</div>
                                <div class="timeline-title">Handover & Shift Logs</div>
                                <div class="timeline-text">
                                    Digitize shift changeovers with patient‑wise
                                    handover summaries and checklists.
                                </div>
                            </div>
                        </div>

                        <!-- Frontdesk tab -->
                        <div class="tab-pane fade" id="tab-frontdesk" role="tabpanel">
                            <div class="timeline-step">
                                <div class="timeline-icon">1</div>
                                <div class="timeline-title">Registration & Verification</div>
                                <div class="timeline-text">
                                    Quickly register walk‑ins, verify insurance, and
                                    capture consent forms at the desk.
                                </div>
                            </div>
                            <div class="timeline-step">
                                <div class="timeline-icon">2</div>
                                <div class="timeline-title">Payments & Invoices</div>
                                <div class="timeline-text">
                                    Collect payments, issue invoices and receipts,
                                    and post adjustments with one click.
                                </div>
                            </div>
                            <div class="timeline-step mb-0">
                                <div class="timeline-icon">3</div>
                                <div class="timeline-title">Queue Management</div>
                                <div class="timeline-text">
                                    Manage check‑ins, track waiting times, and keep
                                    patients informed via displays or SMS.
                                </div>
                            </div>
                        </div>
                    </div>

                </div>
                <div class="col-lg-6 order-1 order-lg-2 text-center slide-in-right">
                    <img src="uploads/fea_4.png"
                         alt="Doctor using workflow dashboard"
                         class="img-fluid hover-lift">
                </div>
            </div>
        </div>
    </section>

    <!-- ELECTRONIC MEDICAL RECORDS -->
    <section class="section bg-light" id="emr">
        <div class="container">
            <div class="row align-items-center gy-4">
                <div class="col-lg-6 text-center slide-in-left">
                    <img src="uploads/fea_5.png"
                         alt="Electronic Medical Records"
                         class="img-fluid hover-lift">
                </div>
                <div class="col-lg-6 slide-in-right">
                    <div class="section-title-sm">Structured Data</div>
                    <h2 class="section-title mb-2">Electronic Medical Records (EMR)</h2>
                    <p class="section-subtitle mb-3">
                        Secure, interoperable, and accessible. Build longitudinal
                        patient records that capture history, reports, and clinical
                        notes and are always available to authorised users.
                    </p>

                    <div class="row g-3">
                        <div class="col-sm-6">
                            <div class="feature-grid-item d-flex gap-3 hover-lift">
                                <div class="feature-grid-icon">
                                    <i class="bi bi-cloud"></i>
                                </div>
                                <div>
                                    <h6>Cloud‑based Access</h6>
                                    <p>View records securely from any connected device
                                       with fine‑grained role permissions.</p>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="feature-grid-item d-flex gap-3 hover-lift">
                                <div class="feature-grid-icon">
                                    <i class="bi bi-file-earmark-medical"></i>
                                </div>
                                <div>
                                    <h6>Structured Templates</h6>
                                    <p>Specialty‑specific templates standardize
                                       documentation and reduce typing.</p>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="feature-grid-item d-flex gap-3 hover-lift">
                                <div class="feature-grid-icon">
                                    <i class="bi bi-lock"></i>
                                </div>
                                <div>
                                    <h6>Audit & Compliance</h6>
                                    <p>End‑to‑end logs of access, edits, and exports,
                                       supporting local health regulations.</p>
                                </div>
                            </div>
                        </div>
                        <div class="col-sm-6">
                            <div class="feature-grid-item d-flex gap-3 hover-lift">
                                <div class="feature-grid-icon">
                                    <i class="bi bi-diagram-3"></i>
                                </div>
                                <div>
                                    <h6>Interoperability</h6>
                                    <p>Exchange data via HL7/FHIR APIs for labs,
                                       imaging, insurers, and national registries.</p>
                                </div>
                            </div>
                        </div>
                    </div>

                </div>
            </div>
        </div>
    </section>

    <!-- APPOINTMENT TRACKING & PATIENT JOURNEY -->
    <section class="section">
        <div class="container">
            <div class="text-center mb-4 fade-in">
                <div class="section-title-sm">The Patient Experience</div>
                <h2 class="section-title">Appointment Tracking &amp; Patient Journey</h2>
                <p class="section-subtitle mx-auto" style="max-width: 540px;">
                    Track every interaction across the continuum of care. From the
                    first call to post‑visit surveys, keep patients informed and
                    engaged at every step.
                </p>
            </div>

            <div class="row g-3">
                <div class="col-md-4">
                    <div class="feature-grid-item d-flex gap-3 fade-in hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-calendar-check"></i>
                        </div>
                        <div>
                            <h6>Real‑Time Status</h6>
                            <p>See where each patient is in the journey—scheduled,
                               checked‑in, in‑consultation, or discharged.</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-grid-item d-flex gap-3 fade-in hover-lift" style="animation-delay: 0.2s;">
                        <div class="feature-grid-icon">
                            <i class="bi bi-bell"></i>
                        </div>
                        <div>
                            <h6>Smart Reminders</h6>
                            <p>Trigger reminders for visits, tests, vaccines, and
                               refills by segment or cohort.</p>
                        </div>
                    </div>
                </div>
                <div class="col-md-4">
                    <div class="feature-grid-item d-flex gap-3 fade-in hover-lift" style="animation-delay: 0.4s;">
                        <div class="feature-grid-icon">
                            <i class="bi bi-chat-dots"></i>
                        </div>
                        <div>
                            <h6>Feedback & NPS</h6>
                            <p>Collect satisfaction scores and feedback to improve
                               service quality and patient loyalty.</p>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- PHARMACY & LAB INTEGRATION -->
    <section class="section bg-light" id="integrations">
        <div class="container">
            <div class="row align-items-center gy-4">
                <div class="col-lg-6 slide-in-left">
                    <div class="section-title-sm">Seamless Integration</div>
                    <h2 class="section-title mb-2">Pharmacy &amp; Laboratory Integration</h2>
                    <p class="section-subtitle mb-3">
                        Ensure smooth data flow between departments with integrated
                        order entry, results, and billing pipes.
                    </p>

                    <div class="feature-grid-item d-flex gap-3 mb-3 hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-flask"></i>
                        </div>
                        <div>
                            <h6>Electronic Orders</h6>
                            <p class="mb-1">Doctors place lab and radiology requests
                               directly from the EMR.</p>
                            <span class="pill-stat">↓ Manual errors</span>
                        </div>
                    </div>

                    <div class="feature-grid-item d-flex gap-3 mb-3 hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-capsule"></i>
                        </div>
                        <div>
                            <h6>Integrated Pharmacy</h6>
                            <p>Convert e‑prescriptions into pick‑lists, track
                               dispensing, and sync stock in real‑time.</p>
                        </div>
                    </div>

                    <div class="feature-grid-item d-flex gap-3 hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-arrow-left-right"></i>
                        </div>
                        <div>
                            <h6>Bi‑directional Results</h6>
                            <p>Lab results and imaging reports automatically attach
                               to the right encounter and patient file.</p>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6 text-center slide-in-right">
                    <img src="uploads/fea_6.png"
                         alt="Pharmacy & Lab Integration"
                         class="img-fluid hover-lift">
                </div>
            </div>
        </div>
    </section>

    <!-- AI-POWERED FEATURES -->
    <section class="section">
        <div class="container">
            <div class="text-center mb-4 fade-in">
                <div class="section-title-sm">Artificial Intelligence</div>
                <h2 class="section-title">AI‑Powered Healthcare Features</h2>
                <p class="section-subtitle mx-auto" style="max-width: 540px;">
                    Put your data to work with assistive AI tools that support
                    clinicians and operations teams—without replacing their
                    judgement.
                </p>
            </div>

            <div class="row align-items-center gy-4 mb-4">
                <div class="col-lg-6 slide-in-left">
                    <div class="feature-grid-item d-flex gap-3 hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-graph-up-arrow"></i>
                        </div>
                        <div>
                            <h6>Smart Medicine Analysis</h6>
                            <p>
                                Analyse prescribed medicines to detect potential
                                interactions, flag duplications, and surface
                                insights on patient adherence and outcomes.
                            </p>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6 text-center slide-in-right">
                    <img src="uploads/fea_7.png"
                         alt="Smart medicine analysis"
                         class="img-fluid hover-lift">
                </div>
            </div>

            <div class="row align-items-center gy-4">
                <div class="col-lg-6 text-center order-1 order-lg-0 slide-in-left">
                    <img src="uploads/fea_8.png"
                         alt="Voice-based AI assistant for patients"
                         class="img-fluid hover-lift">
                </div>
                <div class="col-lg-6 slide-in-right">
                    <div class="feature-grid-item d-flex gap-3 hover-lift">
                        <div class="feature-grid-icon">
                            <i class="bi bi-mic"></i>
                        </div>
                        <div>
                            <h6>Voice‑Based AI Assistant for Patients</h6>
                            <p>
                                Offer a conversational assistant that answers
                                patient questions, explains preparations, and
                                guides them through appointments and check‑ins in
                                real‑time.
                            </p>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </section>

    <!-- SECURITY & COMPLIANCE -->
    <section class="section bg-light" id="security">
        <div class="container">
            <div class="text-center mb-4 fade-in">
                <div class="section-title-sm">Trust &amp; Safety</div>
                <h2 class="section-title">Security &amp; Compliance</h2>
                <p class="section-subtitle mx-auto" style="max-width: 540px;">
                    We adhere to strict security standards so your patient data is
                    always protected and compliant with regional regulations.
                </p>
            </div>

            <div class="row g-3">
                <div class="col-md-3 col-6">
                    <div class="security-card text-center h-100 fade-in hover-lift">
                        <h6 class="mb-1">Data Encryption</h6>
                        <p>256‑bit encryption in transit and at rest.</p>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="security-card text-center h-100 fade-in hover-lift" style="animation-delay: 0.1s;">
                        <h6 class="mb-1">Role‑Based Access</h6>
                        <p>Least‑privilege principles across all modules.</p>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="security-card text-center h-100 fade-in hover-lift" style="animation-delay: 0.2s;">
                        <h6 class="mb-1">Audit Trails</h6>
                        <p>Every login, view, and export fully logged.</p>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="security-card text-center h-100 fade-in hover-lift" style="animation-delay: 0.3s;">
                        <h6 class="mb-1">Global Standards</h6>
                        <p>Architected for HIPAA / GDPR‑aligned deployments.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- WHY CHOOSE CARESUITE -->
    <section class="section">
        <div class="container">
            <div class="row align-items-center gy-4">
                <div class="col-lg-6 slide-in-left">
                    <div class="section-title-sm">Benefits</div>
                    <h2 class="section-title mb-1">Why Choose CareSuite</h2>
                    <p class="section-subtitle mb-3">
                        We combine cutting‑edge technology with user‑centric design
                        to create a platform that doesn't just manage data; it
                        transforms care.
                    </p>

                    <div class="benefit-item">
                        <div class="benefit-icon">✓</div>
                        <span><strong>Comprehensive Modules</strong> — cover OPD, IPD,
                            pharmacy, labs, billing, inventory, and more.</span>
                    </div>
                    <div class="benefit-item">
                        <div class="benefit-icon">✓</div>
                        <span><strong>User‑Friendly Interfaces</strong> — minimal clicks,
                            specialty‑specific flows, and mobile‑ready screens.</span>
                    </div>
                    <div class="benefit-item">
                        <div class="benefit-icon">✓</div>
                        <span><strong>Scalable &amp; Future‑Proof</strong> — multi‑facility,
                            multi‑specialty deployments with robust APIs.</span>
                    </div>
                </div>
                <div class="col-lg-6 text-center slide-in-right">
                    <img src="uploads/wc.png"
                         alt="CareSuite global presence"
                         class="img-fluid hover-lift">
                </div>
            </div>
        </div>
    </section>

    <!-- CTA: READY TO MODERNIZE with Background Image -->
    <!-- CTA: READY TO MODERNIZE with Background Image -->
<section class="cta-section" id="get-started">
    <!-- Background Image for the section -->
    <img src="uploads/Rectangle.png" alt="Healthcare Background" class="cta-bg-img">
    
    <div class="container">
        <div class="cta-card text-center scale-in">
            <span class="badge-soft-green mb-2">Ready to Modernize Your Facility?</span>
            <h2 class="section-title mb-2">Join forward‑thinking hospitals using CareSuite</h2>
            <p class="section-subtitle mb-4">
                See the platform in action with a personalized walkthrough tailored
                to your workflows and specialties.
            </p>
            <div class="d-flex flex-wrap justify-content-center gap-2">
                <a href="#demo" class="btn btn-primary-green hover-lift">Get Started Now</a>
                <a href="#contact" class="btn btn-outline-green hover-lift">Contact Sales</a>
            </div>
        </div>
    </div>
</section>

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
                    <p class="text-light text-lg mb-8" style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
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
                        <li class="mb-3"><a href="Pharmacy_connect.jsp"><i class="fas fa-chevron-right"></i>Pharmacy Management</a></li>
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
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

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
                
                // Set active based on href (simplified logic)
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

        // Intersection Observer for animations
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };

        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('visible');
                }
            });
        }, observerOptions);

        // Observe elements with animation classes
        document.querySelectorAll('.fade-in, .slide-in-left, .slide-in-right, .scale-in').forEach(el => {
            observer.observe(el);
        });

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

        // Smooth scrolling for anchor links
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const targetId = this.getAttribute('href');
                if (targetId === '#') return;
                
                const targetElement = document.querySelector(targetId);
                if (targetElement) {
                    window.scrollTo({
                        top: targetElement.offsetTop - 80,
                        behavior: 'smooth'
                    });
                }
            });
        });

        // Tab switching animation
        document.querySelectorAll('.tab-pills .nav-link').forEach(tab => {
            tab.addEventListener('click', function() {
                document.querySelectorAll('.tab-pills .nav-link').forEach(t => {
                    t.classList.remove('active');
                });
                this.classList.add('active');
            });
        });

        // Add ripple effect to buttons
        document.querySelectorAll('.btn-primary-green, .btn-outline-green, .btn-primary').forEach(button => {
            button.addEventListener('click', function(e) {
                const ripple = document.createElement('span');
                const rect = this.getBoundingClientRect();
                const size = Math.max(rect.width, rect.height);
                const x = e.clientX - rect.left - size / 2;
                const y = e.clientY - rect.top - size / 2;
                
                ripple.style.width = ripple.style.height = size + 'px';
                ripple.style.left = x + 'px';
                ripple.style.top = y + 'px';
                ripple.classList.add('ripple');
                
                this.appendChild(ripple);
                
                setTimeout(() => {
                    ripple.remove();
                }, 600);
            });
        });

        // Add CSS for ripple effect
        const rippleStyle = document.createElement('style');
        rippleStyle.textContent = `
            .ripple {
                position: absolute;
                border-radius: 50%;
                background: rgba(255, 255, 255, 0.3);
                transform: scale(0);
                animation: ripple-animation 0.6s linear;
            }
            
            @keyframes ripple-animation {
                to {
                    transform: scale(4);
                    opacity: 0;
                }
            }
            
            .btn-primary-green, .btn-outline-green, .btn-primary {
                position: relative;
                overflow: hidden;
            }
        `;
        document.head.appendChild(rippleStyle);
    </script>
</body>
</html>