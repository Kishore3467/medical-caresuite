<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>About CareSuite - Transforming Healthcare Management</title>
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
                box-shadow: 0 0 0 0 rgba(140, 179, 105, 0.4);
            }
            70% {
                box-shadow: 0 0 0 10px rgba(140, 179, 105, 0);
            }
            100% {
                box-shadow: 0 0 0 0 rgba(140, 179, 105, 0);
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

        /* About Page Specific Styles */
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
            background-color: var(--primary);
            border-color: var(--primary);
            color: #fff;
        }

        .btn-primary-green:hover {
            background-color: var(--primary-hover);
            border-color: var(--primary-hover);
            transform: translateY(-2px);
        }

        .btn-outline-green {
            color: var(--primary);
            border-color: var(--primary);
            background-color: transparent;
        }

        .btn-outline-green:hover {
            background-color: var(--primary);
            color: #fff;
            transform: translateY(-2px);
        }

        /* Hero Section */
        .about-hero {
            background: linear-gradient(135deg, #f8fbff 0%, #f0f7ff 100%);
            padding: 100px 0 60px;
            position: relative;
            overflow: hidden;
        }

        .dark-mode .about-hero {
            background: linear-gradient(135deg, #1a1f2e 0%, #2d3748 100%);
        }

        .about-hero::before {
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

        .about-hero-content {
            position: relative;
            z-index: 1;
        }

        .hero-badge {
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 1.4px;
            color: #8a94a6;
            font-weight: 600;
            margin-bottom: 1rem;
            display: inline-block;
        }

        .hero-title {
            font-size: 3rem;
            font-weight: 800;
            line-height: 1.2;
            margin-bottom: 1.5rem;
            color: var(--text-color);
        }

        .hero-text {
            font-size: 1.1rem;
            color: var(--text-gray-color);
            line-height: 1.6;
            max-width: 600px;
            margin-bottom: 2rem;
        }

        .hero-stats {
            display: flex;
            gap: 2rem;
            margin-top: 3rem;
        }

        .stat-item {
            text-align: center;
        }

        .stat-number {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--primary);
            line-height: 1;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--text-gray-color);
            margin-top: 0.5rem;
        }

        /* Mission Section */
        .mission-section {
            padding: 80px 0;
            background: var(--background-color);
        }

        .mission-card {
            background: var(--surface-color);
            border-radius: 20px;
            padding: 3rem;
            height: 100%;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }

        .mission-card:hover {
            background: var(--background-color);
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.08);
            transform: translateY(-10px);
        }

        .mission-icon {
            width: 70px;
            height: 70px;
            border-radius: 18px;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.8rem;
            margin-bottom: 1.5rem;
            transition: all 0.3s ease;
        }

        .mission-card:hover .mission-icon {
            background: var(--primary);
            color: white;
            transform: rotate(15deg) scale(1.1);
        }

        .mission-title {
            font-size: 1.3rem;
            font-weight: 700;
            margin-bottom: 1rem;
            color: var(--text-color);
        }

        .mission-text {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* Achievements Section */
        .achievements-section {
            padding: 80px 0;
            background: var(--surface-color);
        }

        .achievement-item {
            text-align: center;
            padding: 2rem;
            transition: all 0.3s ease;
        }

        .achievement-icon {
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.5rem;
            margin: 0 auto 1.5rem;
            transition: all 0.3s ease;
        }

        .achievement-item:hover .achievement-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.2) rotate(15deg);
        }

        .achievement-number {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--text-color);
            line-height: 1;
            margin-bottom: 0.5rem;
        }

        .achievement-label {
            font-size: 1rem;
            color: var(--text-gray-color);
        }

        /* Timeline Section */
        .timeline-section {
            padding: 80px 0;
            background: var(--background-color);
        }

        .timeline-container {
            position: relative;
            max-width: 800px;
            margin: 0 auto;
        }

        .timeline-container::before {
            content: '';
            position: absolute;
            left: 30px;
            top: 0;
            bottom: 0;
            width: 2px;
            background: var(--primary-light);
        }

        .timeline-item {
            position: relative;
            margin-bottom: 3rem;
            padding-left: 80px;
        }

        .timeline-year {
            position: absolute;
            left: 0;
            top: 0;
            width: 60px;
            height: 60px;
            border-radius: 50%;
            background: var(--primary);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 1rem;
            z-index: 1;
        }

        .timeline-content {
            background: var(--surface-color);
            border-radius: 12px;
            padding: 1.5rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }

        .timeline-content:hover {
            background: var(--background-color);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.08);
            transform: translateX(10px);
        }

        .timeline-title {
            font-size: 1.2rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
            color: var(--text-color);
        }

        .timeline-text {
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        /* Team Section */
        .team-section {
            padding: 80px 0;
            background: var(--surface-color);
        }

        .team-member {
            text-align: center;
            padding: 1.5rem;
            transition: all 0.3s ease;
        }

        .team-avatar {
            width: 120px;
            height: 120px;
            border-radius: 50%;
            object-fit: cover;
            margin: 0 auto 1.5rem;
            border: 4px solid var(--primary-light);
            transition: all 0.3s ease;
        }

        .team-member:hover .team-avatar {
            border-color: var(--primary);
            transform: scale(1.05);
        }

        .team-name {
            font-size: 1.1rem;
            font-weight: 700;
            margin-bottom: 0.25rem;
            color: var(--text-color);
        }

        .team-role {
            font-size: 0.9rem;
            color: var(--primary);
            font-weight: 600;
            margin-bottom: 0.5rem;
        }

        .team-bio {
            font-size: 0.85rem;
            color: var(--text-gray-color);
            line-height: 1.5;
        }

        /* Values Section */
        .values-section {
            padding: 80px 0;
            background: var(--background-color);
        }

        .value-card {
            background: var(--surface-color);
            border-radius: 15px;
            padding: 2rem;
            height: 100%;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }

        .value-card:hover {
            background: var(--background-color);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.08);
            transform: translateY(-5px);
        }

        .value-icon {
            width: 50px;
            height: 50px;
            border-radius: 12px;
            background: var(--primary-light);
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.3rem;
            margin-bottom: 1.5rem;
            transition: all 0.3s ease;
        }

        .value-card:hover .value-icon {
            background: var(--primary);
            color: white;
            transform: rotate(15deg);
        }

        .value-title {
            font-size: 1.1rem;
            font-weight: 700;
            margin-bottom: 0.75rem;
            color: var(--text-color);
        }

        .value-text {
            color: var(--text-gray-color);
            line-height: 1.6;
            font-size: 0.9rem;
        }

        /* CTA Section */
        .cta-section {
            padding: 80px 0;
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-hover) 100%);
            color: white;
        }

        .cta-title {
            font-size: 2.5rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }

        .cta-text {
            font-size: 1.1rem;
            opacity: 0.9;
            margin-bottom: 2rem;
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        .cta-btn {
            background: white;
            color: var(--primary);
            border: none;
            padding: 0.8rem 2rem;
            border-radius: 30px;
            font-weight: 600;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .cta-btn:hover {
            background: #f8fbff;
            transform: translateY(-3px);
            box-shadow: 0 10px 25px rgba(0, 0, 0, 0.1);
        }

        .btn-outline-light {
            border: 2px solid white;
            color: white;
            background: transparent;
            padding: 0.8rem 2rem;
            border-radius: 30px;
            font-weight: 600;
            transition: all 0.3s ease;
            text-decoration: none;
            display: inline-block;
        }

        .btn-outline-light:hover {
            background: white;
            color: var(--primary);
            transform: translateY(-3px);
        }

        /* Helper Classes */
        .section-title-sm {
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 1.4px;
            color: #8a94a6;
            font-weight: 600;
            margin-bottom: 0.2rem;
        }

        .section-title {
            font-size: 2rem;
            font-weight: 700;
            margin-bottom: 1rem;
            color: var(--text-color);
        }

        .section-subtitle {
            color: var(--text-gray-color);
            font-size: 1rem;
            line-height: 1.6;
            max-width: 600px;
        }

        .text-center {
            text-align: center;
        }

        .mx-auto {
            margin-left: auto;
            margin-right: auto;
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

        /* Responsive Design */
        @media (max-width: 768px) {
            .hero-title {
                font-size: 2.2rem;
            }
            
            .hero-stats {
                flex-direction: column;
                gap: 1.5rem;
            }
            
            .timeline-container::before {
                left: 25px;
            }
            
            .timeline-item {
                padding-left: 60px;
            }
            
            .timeline-year {
                width: 50px;
                height: 50px;
                font-size: 0.9rem;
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
                        <a href="About_us.jsp" class="nav-link active">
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
                    <a href="About_us.jsp" class="mobile-nav-link active">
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

    <!-- HERO SECTION -->
    <section class="about-hero">
        <div class="container">
            <div class="row align-items-center">
                <div class="col-lg-6 about-hero-content fade-in">
                    <span class="hero-badge">ABOUT CARESUITE</span>
                    <h1 class="hero-title">Transforming Healthcare Through Technology</h1>
                    <p class="hero-text">
                        At CareSuite, we believe that exceptional healthcare should be accessible, 
                        efficient, and patient-centered. Our mission is to empower healthcare 
                        providers with intelligent tools that streamline operations, enhance 
                        patient care, and drive better outcomes.
                    </p>
                    <div class="hero-stats slide-in-left">
                        <div class="stat-item">
                            <div class="stat-number" data-count="500">500+</div>
                            <div class="stat-label">Healthcare Facilities</div>
                        </div>
                        <div class="stat-item">
                            <div class="stat-number" data-count="21">21+</div>
                            <div class="stat-label">Countries Served</div>
                        </div>
                        <div class="stat-item">
                            <div class="stat-number" data-count="20000">20000+</div>
                            <div class="stat-label">Patients Managed</div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6 text-center slide-in-right">
                    <img src="uploads/about.png" alt="CareSuite Team" class="img-fluid floating" style="max-width: 90%;">
                </div>
            </div>
        </div>
    </section>

    <!-- MISSION & VISION -->
    <section class="mission-section">
        <div class="container">
            <div class="text-center mb-5 fade-in">
                <span class="section-title-sm">Our Purpose</span>
                <h2 class="section-title">Mission & Vision</h2>
                <p class="section-subtitle mx-auto">
                    We're dedicated to creating a future where healthcare providers can focus 
                    on what matters most—delivering exceptional care.
                </p>
            </div>

            <div class="row g-4">
                <div class="col-lg-6 slide-in-left">
                    <div class="mission-card hover-lift">
                        <div class="mission-icon">
                            <i class="bi bi-bullseye"></i>
                        </div>
                        <h3 class="mission-title">Our Mission</h3>
                        <p class="mission-text">
                            To revolutionize healthcare management by providing innovative, 
                            intuitive, and integrated solutions that optimize clinical workflows, 
                            improve operational efficiency, and enhance patient experiences across 
                            the entire continuum of care.
                        </p>
                    </div>
                </div>
                <div class="col-lg-6 slide-in-right">
                    <div class="mission-card hover-lift">
                        <div class="mission-icon">
                            <i class="bi bi-eye"></i>
                        </div>
                        <h3 class="mission-title">Our Vision</h3>
                        <p class="mission-text">
                            To become the global standard for healthcare management platforms, 
                            connecting every stakeholder in the healthcare ecosystem through 
                            intelligent technology that makes quality healthcare accessible, 
                            affordable, and effective for everyone, everywhere.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- ACHIEVEMENTS -->
    <section class="achievements-section">
        <div class="container">
            <div class="text-center mb-5 fade-in">
                <span class="section-title-sm">Our Impact</span>
                <h2 class="section-title">Transforming Healthcare Delivery</h2>
                <p class="section-subtitle mx-auto">
                    Making a measurable difference in healthcare facilities worldwide
                </p>
            </div>

            <div class="row g-4">
                <div class="col-md-3 col-6">
                    <div class="achievement-item fade-in hover-lift">
                        <div class="achievement-icon">
                            <i class="bi bi-clock"></i>
                        </div>
                        <div class="achievement-number">40%</div>
                        <div class="achievement-label">Reduced Wait Times</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="achievement-item fade-in hover-lift" style="animation-delay: 0.1s;">
                        <div class="achievement-icon">
                            <i class="bi bi-check-circle"></i>
                        </div>
                        <div class="achievement-number">99.9%</div>
                        <div class="achievement-label">System Uptime</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="achievement-item fade-in hover-lift" style="animation-delay: 0.2s;">
                        <div class="achievement-icon">
                            <i class="bi bi-people"></i>
                        </div>
                        <div class="achievement-number">85%</div>
                        <div class="achievement-label">Staff Efficiency Gain</div>
                    </div>
                </div>
                <div class="col-md-3 col-6">
                    <div class="achievement-item fade-in hover-lift" style="animation-delay: 0.3s;">
                        <div class="achievement-icon">
                            <i class="bi bi-heart"></i>
                        </div>
                        <div class="achievement-number">95%</div>
                        <div class="achievement-label">Patient Satisfaction</div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- OUR JOURNEY -->
    <section class="timeline-section">
        <div class="container">
            <div class="text-center mb-5 fade-in">
                <span class="section-title-sm">Our Journey</span>
                <h2 class="section-title">Milestones & Achievements</h2>
                <p class="section-subtitle mx-auto">
                    From startup to industry leader—our path to transforming healthcare
                </p>
            </div>

            <div class="timeline-container fade-in">
                <div class="timeline-item slide-in-left">
                    <div class="timeline-year">2018</div>
                    <div class="timeline-content hover-lift">
                        <h4 class="timeline-title">Foundation & First Release</h4>
                        <p class="timeline-text">
                            CareSuite was founded by healthcare and technology veterans 
                            who recognized the need for integrated hospital management. 
                            Launched our first basic HMS for small clinics.
                        </p>
                    </div>
                </div>

                <div class="timeline-item slide-in-right">
                    <div class="timeline-year">2019</div>
                    <div class="timeline-content hover-lift">
                        <h4 class="timeline-title">EMR Integration & Expansion</h4>
                        <p class="timeline-text">
                            Introduced comprehensive Electronic Medical Records and 
                            expanded to serve 50+ hospitals across 3 countries. 
                            Received "Best Healthcare Startup" award.
                        </p>
                    </div>
                </div>

                <div class="timeline-item slide-in-left">
                    <div class="timeline-year">2020</div>
                    <div class="timeline-content hover-lift">
                        <h4 class="timeline-title">Pandemic Response & Telehealth</h4>
                        <p class="timeline-text">
                            Rapidly developed telehealth features to support healthcare 
                            during COVID-19. Served 200+ hospitals globally and 
                            processed over 1 million teleconsultations.
                        </p>
                    </div>
                </div>

                <div class="timeline-item slide-in-right">
                    <div class="timeline-year">2022</div>
                    <div class="timeline-content hover-lift">
                        <h4 class="timeline-title">AI Features & Enterprise Scale</h4>
                        <p class="timeline-text">
                            Launched AI-powered features including smart medicine analysis 
                            and voice assistants. Expanded to serve enterprise hospital 
                            chains with 500+ facilities.
                        </p>
                    </div>
                </div>

                <div class="timeline-item slide-in-left">
                    <div class="timeline-year">2024</div>
                    <div class="timeline-content hover-lift">
                        <h4 class="timeline-title">Global Leadership</h4>
                        <p class="timeline-text">
                            Recognized as a global leader in healthcare management systems. 
                            Serving 50+ countries with comprehensive suite covering 
                            operations, clinical workflows, and patient engagement.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- OUR TEAM -->
    <section class="team-section">
        <div class="container">
            <div class="text-center mb-5 fade-in">
                <span class="section-title-sm">Leadership</span>
                <h2 class="section-title">Meet Our Leadership Team</h2>
                <p class="section-subtitle mx-auto">
                    Experienced professionals passionate about transforming healthcare
                </p>
            </div>

            <div class="row g-4">
                <div class="col-md-3 col-sm-6">
                    <div class="team-member slide-in-left hover-lift">
                        <img src="uploads/abo_2.png" alt="Dr. Sarah Chen" class="team-avatar">
                        <h4 class="team-name">Dr. Sarah Chen</h4>
                        <div class="team-role">CEO & Founder</div>
                        <p class="team-bio">
                            Former hospital administrator with 15+ years in healthcare 
                            operations and digital transformation.
                        </p>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="team-member fade-in hover-lift" style="animation-delay: 0.1s;">
                        <img src="uploads/abo_3.png" alt="Michael Rodriguez" class="team-avatar">
                        <h4 class="team-name">Michael Rodriguez</h4>
                        <div class="team-role">CTO</div>
                        <p class="team-bio">
                            Technology leader with expertise in cloud infrastructure, 
                            AI, and healthcare data security.
                        </p>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="team-member fade-in hover-lift" style="animation-delay: 0.2s;">
                        <img src="uploads/abo_1.png" alt="Dr. James Wilson" class="team-avatar">
                        <h4 class="team-name">Dr. James Wilson</h4>
                        <div class="team-role">Chief Medical Officer</div>
                        <p class="team-bio">
                            Practicing physician and healthcare informatics specialist 
                            focused on clinical workflow optimization.
                        </p>
                    </div>
                </div>
                <div class="col-md-3 col-sm-6">
                    <div class="team-member slide-in-right hover-lift">
                        <img src="uploads/abo_2.png" alt="Priya Sharma" class="team-avatar">
                        <h4 class="team-name">Priya Sharma</h4>
                        <div class="team-role">Head of Product</div>
                        <p class="team-bio">
                            Product strategist with experience building enterprise 
                            software for healthcare and life sciences.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- OUR VALUES -->
    <section class="values-section">
        <div class="container">
            <div class="text-center mb-5 fade-in">
                <span class="section-title-sm">What Drives Us</span>
                <h2 class="section-title">Our Core Values</h2>
                <p class="section-subtitle mx-auto">
                    The principles that guide everything we do at CareSuite
                </p>
            </div>

            <div class="row g-4">
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift">
                        <div class="value-icon">
                            <i class="bi bi-heart-pulse"></i>
                        </div>
                        <h3 class="value-title">Patient-Centered</h3>
                        <p class="value-text">
                            Every feature we build prioritizes patient safety, privacy, 
                            and experience. We believe technology should enhance human 
                            connection in healthcare.
                        </p>
                    </div>
                </div>
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift" style="animation-delay: 0.1s;">
                        <div class="value-icon">
                            <i class="bi bi-shield-check"></i>
                        </div>
                        <h3 class="value-title">Security First</h3>
                        <p class="value-text">
                            We maintain the highest standards of data security and 
                            compliance. Patient data protection is our top priority, 
                            not an afterthought.
                        </p>
                    </div>
                </div>
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift" style="animation-delay: 0.2s;">
                        <div class="value-icon">
                            <i class="bi bi-lightbulb"></i>
                        </div>
                        <h3 class="value-title">Continuous Innovation</h3>
                        <p class="value-text">
                            We constantly evolve our platform based on user feedback 
                            and technological advancements to stay at the forefront 
                            of healthcare innovation.
                        </p>
                    </div>
                </div>
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift" style="animation-delay: 0.3s;">
                        <div class="value-icon">
                            <i class="bi bi-people"></i>
                        </div>
                        <h3 class="value-title">Collaboration</h3>
                        <p class="value-text">
                            We work closely with healthcare providers, administrators, 
                            and patients to co-create solutions that truly meet their needs.
                        </p>
                    </div>
                </div>
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift" style="animation-delay: 0.4s;">
                        <div class="value-icon">
                            <i class="bi bi-globe"></i>
                        </div>
                        <h3 class="value-title">Global Accessibility</h3>
                        <p class="value-text">
                            We design for diverse healthcare systems worldwide, ensuring 
                            our solutions are accessible and effective across different 
                            regions and resource settings.
                        </p>
                    </div>
                </div>
                <div class="col-lg-4 col-md-6">
                    <div class="value-card fade-in hover-lift" style="animation-delay: 0.5s;">
                        <div class="value-icon">
                            <i class="bi bi-graph-up"></i>
                        </div>
                        <h3 class="value-title">Measurable Impact</h3>
                        <p class="value-text">
                            We focus on delivering tangible improvements in efficiency, 
                            cost savings, and clinical outcomes that our customers can 
                            measure and celebrate.
                        </p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA SECTION -->
    <section class="cta-section">
        <div class="container">
            <div class="text-center scale-in">
                <h2 class="cta-title">Ready to Transform Your Healthcare Facility?</h2>
                <p class="cta-text">
                    Join thousands of healthcare providers who trust CareSuite to power 
                    their operations and enhance patient care.
                </p>
                <div class="d-flex flex-wrap justify-content-center gap-3">
                    <a href="#" class="cta-btn hover-lift">Request a Demo</a>
                    <a href="#" class="btn-outline-light hover-lift">Contact Our Team</a>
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
                    <p class="text-lg mb-8" style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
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

        // Animated counters
        const statNumbers = document.querySelectorAll('.stat-number');
        statNumbers.forEach(stat => {
            const target = parseInt(stat.getAttribute('data-count'));
            const suffix = stat.textContent.includes('+') ? '+' : '';
            let current = 0;
            const increment = target / 50;
            
            const updateCounter = () => {
                if (current < target) {
                    current += increment;
                    stat.textContent = Math.floor(current) + suffix;
                    setTimeout(updateCounter, 50);
                } else {
                    stat.textContent = target + suffix;
                }
            };
            
            // Start counter when element is visible
            const counterObserver = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        updateCounter();
                        counterObserver.unobserve(entry.target);
                    }
                });
            }, { threshold: 0.5 });
            
            counterObserver.observe(stat);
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

        // Hover effect for cards with delay
        document.querySelectorAll('.mission-card, .value-card, .timeline-content, .team-member').forEach(card => {
            card.addEventListener('mouseenter', function() {
                this.style.transitionDelay = '0s';
            });
            
            card.addEventListener('mouseleave', function() {
                this.style.transitionDelay = '0.1s';
            });
        });

        // Add ripple effect to buttons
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
            
            .btn-primary-green, .btn-outline-green, .cta-btn, .btn-outline-light {
                position: relative;
                overflow: hidden;
            }
        `;
        document.head.appendChild(rippleStyle);

        document.querySelectorAll('.btn-primary-green, .btn-outline-green, .cta-btn, .btn-outline-light').forEach(button => {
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
    </script>
</body>
</html>