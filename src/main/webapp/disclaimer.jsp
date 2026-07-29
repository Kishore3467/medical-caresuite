<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Disclaimer</title>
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
            --primary-light: rgba(140, 179, 105, 0.2);
            --primary-glow: rgba(140, 179, 105, 0.3);
            --warning: #f59e0b;
            --warning-light: rgba(245, 158, 11, 0.1);
            --danger: #ef4444;
            --danger-light: rgba(239, 68, 68, 0.1);
            --info: #3b82f6;
            --info-light: rgba(59, 130, 246, 0.1);
            --success: #10b981;
            --success-light: rgba(16, 185, 129, 0.1);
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
            --shadow-sm: 0 2px 8px rgba(0,0,0,0.05);
            --shadow-md: 0 4px 12px rgba(0,0,0,0.1);
            --shadow-lg: 0 8px 24px rgba(0,0,0,0.15);
            --shadow-xl: 0 20px 40px rgba(0,0,0,0.2);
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
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 1.5rem;
        }

        /* Typography */
        h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 3rem;
            font-weight: 800;
            margin-bottom: 1rem;
            background: linear-gradient(135deg, var(--primary), #3b82f6);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        h2 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.8rem;
            font-weight: 700;
            margin: 2rem 0 1rem;
            color: var(--text-color);
            position: relative;
            display: inline-block;
        }

        h2:after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 0;
            width: 60px;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), transparent);
            border-radius: 2px;
        }

        h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 600;
            margin: 1.5rem 0 0.75rem;
            color: var(--text-color);
        }

        p {
            margin-bottom: 1rem;
            color: var(--text-gray-color);
            font-size: 1rem;
            line-height: 1.8;
        }

        /* Header */
        .modern-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background: rgba(244, 247, 250, 0.95);
            backdrop-filter: blur(10px);
            transition: all 0.3s ease;
            border-bottom: 1px solid var(--border-color);
        }

        .dark-mode .modern-header {
            background: rgba(17, 24, 39, 0.95);
        }

        .compact-nav {
            padding: 12px 0;
        }

        .compact-nav .container {
            max-width: 1280px;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .logo:hover {
            transform: scale(1.05);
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
            transform: translateY(-2px);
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
            transition: all 0.3s ease;
        }

        .btn-login:hover {
            background: var(--surface-color);
            transform: translateY(-2px);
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
        }

        @media (min-width: 1024px) {
            .mobile-menu-btn {
                display: none;
            }
        }

        /* Disclaimer Hero */
        .disclaimer-hero {
            position: relative;
            padding: 80px 0 60px;
            background: #8cb369 ;
            overflow: hidden;
        }

        .disclaimer-hero:before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" opacity="0.1"><path d="M10 50 L50 10 L90 50 L50 90 Z" fill="white"/></svg>');
            background-size: 50px;
            animation: rotate 30s linear infinite;
        }

        @keyframes rotate {
            from { transform: rotate(0deg); }
            to { transform: rotate(360deg); }
        }

        .disclaimer-hero-content {
            position: relative;
            z-index: 2;
            text-align: center;
            color: white;
        }

        .disclaimer-hero h1 {
            color: white;
            background: none;
            -webkit-text-fill-color: white;
            font-size: 3.5rem;
            margin-bottom: 1rem;
            text-shadow: 0 2px 10px rgba(0,0,0,0.2);
        }

        .disclaimer-hero p {
            color: rgba(255, 255, 255, 0.9);
            font-size: 1.2rem;
            max-width: 700px;
            margin: 0 auto;
        }

        .hero-badge {
            display: inline-block;
            background: rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
            padding: 8px 20px;
            border-radius: 40px;
            font-size: 0.9rem;
            margin-bottom: 20px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            color: white;
        }

        /* Main Content */
        .disclaimer-content {
            padding: 60px 0;
            background: var(--background-color);
        }

        /* Floating Cards */
        .floating-cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 25px;
            margin-bottom: 50px;
        }

        .floating-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            padding: 30px;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            position: relative;
            overflow: hidden;
            box-shadow: var(--shadow-md);
        }

        .floating-card:hover {
            transform: translateY(-10px) rotate(1deg);
            box-shadow: var(--shadow-xl);
            border-color: var(--primary);
        }

        .floating-card:before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), #3b82f6, var(--primary));
            transform: translateX(-100%);
            transition: transform 0.6s ease;
        }

        .floating-card:hover:before {
            transform: translateX(0);
        }

        .card-icon {
            width: 70px;
            height: 70px;
            background: var(--primary-light);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 25px;
            font-size: 2rem;
            color: var(--primary);
            transition: all 0.4s ease;
        }

        .floating-card:hover .card-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
        }

        .floating-card h3 {
            font-size: 1.4rem;
            margin-bottom: 15px;
            color: var(--text-color);
        }

        .floating-card p {
            color: var(--text-gray-color);
            margin-bottom: 20px;
        }

        .card-tag {
            display: inline-block;
            padding: 4px 12px;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        /* Warning Boxes */
        .warning-box {
            background: var(--warning-light);
            border-left: 6px solid var(--warning);
            border-radius: 16px;
            padding: 25px 30px;
            margin: 30px 0;
            display: flex;
            align-items: center;
            gap: 20px;
            transition: all 0.3s ease;
        }

        .warning-box:hover {
            transform: translateX(10px);
            box-shadow: var(--shadow-lg);
        }

        .warning-icon {
            width: 60px;
            height: 60px;
            background: var(--warning);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            flex-shrink: 0;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { transform: scale(1); }
            50% { transform: scale(1.1); }
        }

        .warning-content {
            flex: 1;
        }

        .warning-content h4 {
            font-size: 1.2rem;
            margin-bottom: 5px;
            color: var(--warning);
        }

        .warning-content p {
            margin-bottom: 0;
            color: var(--text-color);
        }

        .danger-box {
            background: var(--danger-light);
            border-left: 6px solid var(--danger);
            border-radius: 16px;
            padding: 25px 30px;
            margin: 30px 0;
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .danger-icon {
            width: 60px;
            height: 60px;
            background: var(--danger);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            flex-shrink: 0;
        }

        .info-box {
            background: var(--info-light);
            border-left: 6px solid var(--info);
            border-radius: 16px;
            padding: 25px 30px;
            margin: 30px 0;
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .info-icon {
            width: 60px;
            height: 60px;
            background: var(--info);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            flex-shrink: 0;
        }

        .success-box {
            background: var(--success-light);
            border-left: 6px solid var(--success);
            border-radius: 16px;
            padding: 25px 30px;
            margin: 30px 0;
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .success-icon {
            width: 60px;
            height: 60px;
            background: var(--success);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            flex-shrink: 0;
        }

        /* Accordion */
        .accordion-section {
            margin: 40px 0;
        }

        .accordion-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            margin-bottom: 15px;
            overflow: hidden;
            transition: all 0.3s ease;
        }

        .accordion-item:hover {
            border-color: var(--primary);
            box-shadow: var(--shadow-md);
        }

        .accordion-header {
            padding: 20px 25px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: space-between;
            transition: all 0.3s ease;
        }

        .accordion-header:hover {
            background: var(--primary-light);
        }

        .accordion-header h3 {
            margin: 0;
            font-size: 1.2rem;
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .accordion-header i {
            color: var(--primary);
            transition: transform 0.3s ease;
        }

        .accordion-header.active i {
            transform: rotate(180deg);
        }

        .accordion-content {
            max-height: 0;
            padding: 0 25px;
            overflow: hidden;
            transition: all 0.3s ease;
            background: var(--background-color);
        }

        .accordion-content.show {
            max-height: 500px;
            padding: 20px 25px;
        }

        /* Disclaimer Grid */
        .disclaimer-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 30px;
            margin: 40px 0;
        }

        .disclaimer-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .disclaimer-item:hover {
            transform: translateY(-5px);
            border-color: var(--primary);
            box-shadow: var(--shadow-lg);
        }

        .disclaimer-item:after {
            content: '';
            position: absolute;
            bottom: 0;
            right: 0;
            width: 100px;
            height: 100px;
            background: linear-gradient(135deg, transparent, var(--primary-light));
            border-radius: 50%;
            transform: translate(30px, 30px);
            opacity: 0.3;
        }

        .item-icon {
            width: 50px;
            height: 50px;
            background: var(--primary-light);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 20px;
            font-size: 1.5rem;
            color: var(--primary);
        }

        .disclaimer-item h4 {
            font-size: 1.2rem;
            margin-bottom: 10px;
            color: var(--text-color);
        }

        .disclaimer-item p {
            color: var(--text-gray-color);
            margin-bottom: 0;
        }

        /* Timeline */
        .timeline-container {
            margin: 50px 0;
            position: relative;
        }

        .timeline-container:before {
            content: '';
            position: absolute;
            left: 30px;
            top: 0;
            bottom: 0;
            width: 4px;
            background: linear-gradient(to bottom, var(--primary), var(--info));
            border-radius: 2px;
        }

        .timeline-item {
            position: relative;
            padding-left: 80px;
            margin-bottom: 40px;
        }

        .timeline-dot {
            position: absolute;
            left: 18px;
            width: 28px;
            height: 28px;
            background: white;
            border: 4px solid var(--primary);
            border-radius: 50%;
            z-index: 2;
            animation: glow 2s infinite;
        }

        @keyframes glow {
            0%, 100% { box-shadow: 0 0 0 0 var(--primary-glow); }
            50% { box-shadow: 0 0 20px 5px var(--primary-glow); }
        }

        .timeline-content {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 25px;
            transition: all 0.3s ease;
        }

        .timeline-content:hover {
            transform: translateX(10px);
            border-color: var(--primary);
            box-shadow: var(--shadow-md);
        }

        .timeline-date {
            display: inline-block;
            padding: 4px 12px;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            margin-bottom: 10px;
        }

        /* Badges */
        .badge-container {
            display: flex;
            flex-wrap: wrap;
            gap: 15px;
            margin: 30px 0;
        }

        .badge {
            padding: 10px 25px;
            border-radius: 40px;
            font-weight: 500;
            font-size: 0.9rem;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            transition: all 0.3s ease;
            cursor: default;
        }

        .badge:hover {
            transform: scale(1.05);
        }

        .badge-warning {
            background: var(--warning-light);
            color: var(--warning);
            border: 1px solid var(--warning);
        }

        .badge-danger {
            background: var(--danger-light);
            color: var(--danger);
            border: 1px solid var(--danger);
        }

        .badge-info {
            background: var(--info-light);
            color: var(--info);
            border: 1px solid var(--info);
        }

        .badge-success {
            background: var(--success-light);
            color: var(--success);
            border: 1px solid var(--success);
        }

        /* Contact Card */
        .contact-card {
            background: linear-gradient(135deg, var(--primary), #3b82f6);
            border-radius: 30px;
            padding: 50px;
            color: white;
            margin: 60px 0;
            position: relative;
            overflow: hidden;
            box-shadow: var(--shadow-xl);
        }

        .contact-card:before {
            content: '';
            position: absolute;
            top: -50px;
            right: -50px;
            width: 200px;
            height: 200px;
            background: rgba(255,255,255,0.1);
            border-radius: 50%;
        }

        .contact-card:after {
            content: '';
            position: absolute;
            bottom: -80px;
            left: -80px;
            width: 300px;
            height: 300px;
            background: rgba(255,255,255,0.1);
            border-radius: 50%;
        }

        .contact-content {
            position: relative;
            z-index: 2;
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 40px;
            align-items: center;
        }

        .contact-info h3 {
            color: white;
            font-size: 2rem;
            margin-bottom: 15px;
        }

        .contact-info p {
            color: rgba(255,255,255,0.9);
            margin-bottom: 20px;
        }

        .contact-details {
            background: rgba(255,255,255,0.1);
            backdrop-filter: blur(10px);
            border-radius: 20px;
            padding: 30px;
            border: 1px solid rgba(255,255,255,0.2);
        }

        .contact-detail-item {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 20px;
        }

        .contact-detail-icon {
            width: 50px;
            height: 50px;
            background: rgba(255,255,255,0.2);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.2rem;
        }

        .contact-detail-text h4 {
            color: white;
            font-size: 1rem;
            margin-bottom: 4px;
            opacity: 0.8;
        }

        .contact-detail-text p {
            color: white;
            font-weight: 600;
            margin-bottom: 0;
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
            transition: all 0.3s ease;
            display: inline-block;
        }

        .footer-links a:hover {
            color: var(--primary);
            transform: translateX(5px);
        }

        .social-icon {
            display: flex;
            align-items: center;
            justify-content: center;
            width: 40px;
            height: 40px;
            background: rgba(255,255,255,0.05);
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
            background: linear-gradient(135deg, var(--primary), var(--info));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            z-index: 100;
            transition: all 0.3s ease;
            animation: float 3s ease-in-out infinite;
        }

        .dark-mode-toggle:hover {
            transform: scale(1.1) rotate(180deg);
        }

        @keyframes float {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }

        /* Responsive */
        @media (max-width: 1024px) {
            .disclaimer-grid {
                grid-template-columns: 1fr;
            }
            
            .contact-content {
                grid-template-columns: 1fr;
            }
            
            .footer-grid-elite {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            h1 {
                font-size: 2.5rem;
            }
            
            .warning-box, .danger-box, .info-box, .success-box {
                flex-direction: column;
                text-align: center;
            }
            
            .footer-grid-elite {
                grid-template-columns: 1fr;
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

        
    </header>

    <!-- Disclaimer Hero -->
    <section class="disclaimer-hero">
        <div class="container">
            <div class="disclaimer-hero-content">
                <span class="hero-badge">
                    <i class="fas fa-exclamation-triangle me-2"></i>
                    Please Read Carefully
                </span>
                <h1>Important Disclaimers</h1>
                <p>Understanding your rights, responsibilities, and the limitations of our services</p>
            </div>
        </div>
    </section>

    <!-- Main Content -->
    <section class="disclaimer-content">
        <div class="container">
            <!-- Floating Cards Overview -->
            <div class="floating-cards">
                <div class="floating-card">
                    <div class="card-icon">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <h3>No Doctor-Patient Relationship</h3>
                    <p>Using CareSuite does not create a doctor-patient relationship. We provide tools, not medical advice.</p>
                    <span class="card-tag">Legal Notice</span>
                </div>

                <div class="floating-card">
                    <div class="card-icon">
                        <i class="fas fa-flask"></i>
                    </div>
                    <h3>Lab Results Disclaimer</h3>
                    <p>Lab results are provided as received. Always consult your doctor for interpretation.</p>
                    <span class="card-tag">Medical Advisory</span>
                </div>

                <div class="floating-card">
                    <div class="card-icon">
                        <i class="fas fa-pills"></i>
                    </div>
                    <h3>Medication Information</h3>
                    <p>Prescription information is for reference only. Follow your doctor's instructions.</p>
                    <span class="card-tag">Safety First</span>
                </div>
            </div>

            <!-- Warning Boxes -->
            <div class="warning-box">
                <div class="warning-icon">
                    <i class="fas fa-exclamation"></i>
                </div>
                <div class="warning-content">
                    <h4>⚠️ Not for Emergencies</h4>
                    <p>CareSuite is NOT for medical emergencies. If you have a medical emergency, call your emergency services (911 in the US) immediately. Do not wait for responses through our platform.</p>
                </div>
            </div>

            <div class="danger-box">
                <div class="danger-icon">
                    <i class="fas fa-ban"></i>
                </div>
                <div class="warning-content">
                    <h4>🚫 No Medical Advice</h4>
                    <p>CareSuite does not provide medical advice, diagnosis, or treatment. The information provided through our platform is for informational purposes only and is not a substitute for professional medical advice.</p>
                </div>
            </div>

            <!-- Badge Collection -->
            <div class="badge-container">
                <span class="badge badge-warning"><i class="fas fa-clock"></i> 24/7 Availability</span>
                <span class="badge badge-info"><i class="fas fa-shield-alt"></i> HIPAA Compliant</span>
                <span class="badge badge-success"><i class="fas fa-check-circle"></i> Verified Data</span>
                <span class="badge badge-danger"><i class="fas fa-exclamation-circle"></i> Emergency? Call 911</span>
            </div>

            <!-- Timeline -->
            <h2>When to Use vs. When to Call Emergency</h2>
            <div class="timeline-container">
                <div class="timeline-item">
                    <div class="timeline-dot"></div>
                    <div class="timeline-content">
                        <span class="timeline-date">✅ APPROPRIATE USE</span>
                        <h4>Schedule Routine Appointments</h4>
                        <p>Use CareSuite to book check-ups, follow-ups, and non-urgent consultations with your healthcare providers.</p>
                    </div>
                </div>

                <div class="timeline-item">
                    <div class="timeline-dot"></div>
                    <div class="timeline-content">
                        <span class="timeline-date">✅ APPROPRIATE USE</span>
                        <h4>View Lab Results</h4>
                        <p>Access your test results securely. Share them with your doctor during your next visit.</p>
                    </div>
                </div>

                <div class="timeline-item">
                    <div class="timeline-dot"></div>
                    <div class="timeline-content">
                        <span class="timeline-date" style="background: var(--danger-light); color: var(--danger);">🚨 EMERGENCY - CALL 911</span>
                        <h4>Chest Pain or Difficulty Breathing</h4>
                        <p>Do NOT use CareSuite. Call emergency services immediately.</p>
                    </div>
                </div>

                <div class="timeline-item">
                    <div class="timeline-dot"></div>
                    <div class="timeline-content">
                        <span class="timeline-date" style="background: var(--danger-light); color: var(--danger);">🚨 EMERGENCY - CALL 911</span>
                        <h4>Severe Bleeding or Trauma</h4>
                        <p>Seek immediate emergency care. Do not wait for online responses.</p>
                    </div>
                </div>
            </div>

            <!-- Disclaimer Grid -->
            <h2>Detailed Disclaimers</h2>
            <div class="disclaimer-grid">
                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-stethoscope"></i>
                    </div>
                    <h4>Medical Information</h4>
                    <p>All content, including text, graphics, images, and information, is for general informational purposes only. It does not constitute medical advice and should not be relied upon for making medical decisions.</p>
                </div>

                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-vial"></i>
                    </div>
                    <h4>Laboratory Results</h4>
                    <p>Lab results are displayed exactly as received from the laboratory. We do not verify, interpret, or validate results. Always consult your healthcare provider for result interpretation.</p>
                </div>

                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-prescription"></i>
                    </div>
                    <h4>Prescription Information</h4>
                    <p>Medication information, including dosages and interactions, is for reference. Always follow your doctor's prescription exactly as written.</p>
                </div>

                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-calendar-check"></i>
                    </div>
                    <h4>Appointment Scheduling</h4>
                    <p>While we facilitate appointment scheduling, we are not responsible for provider availability, cancellations, or wait times.</p>
                </div>

                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-file-invoice"></i>
                    </div>
                    <h4>Billing and Insurance</h4>
                    <p>Billing information is provided for convenience. Final charges are determined by your healthcare provider and insurance company.</p>
                </div>

                <div class="disclaimer-item">
                    <div class="item-icon">
                        <i class="fas fa-shield-virus"></i>
                    </div>
                    <h4>Data Accuracy</h4>
                    <p>While we strive for accuracy, we do not guarantee that all information is error-free. Please verify critical information with your provider.</p>
                </div>
            </div>

            <!-- Accordion for Legal Details -->
            <h2>Legal Details</h2>
            <div class="accordion-section">
                <div class="accordion-item">
                    <div class="accordion-header" onclick="toggleAccordion(this)">
                        <h3>
                            <i class="fas fa-gavel"></i>
                            No Warranty
                        </h3>
                        <i class="fas fa-chevron-down"></i>
                    </div>
                    <div class="accordion-content">
                        <p>THE SERVICES ARE PROVIDED "AS IS" AND "AS AVAILABLE" WITHOUT WARRANTIES OF ANY KIND, EITHER EXPRESS OR IMPLIED. WE DISCLAIM ALL WARRANTIES, INCLUDING IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT.</p>
                        <p>We do not warrant that the services will be uninterrupted, timely, secure, or error-free.</p>
                    </div>
                </div>

                <div class="accordion-item">
                    <div class="accordion-header" onclick="toggleAccordion(this)">
                        <h3>
                            <i class="fas fa-balance-scale"></i>
                            Limitation of Liability
                        </h3>
                        <i class="fas fa-chevron-down"></i>
                    </div>
                    <div class="accordion-content">
                        <p>TO THE MAXIMUM EXTENT PERMITTED BY LAW, CARESUITE SHALL NOT BE LIABLE FOR ANY INDIRECT, INCIDENTAL, SPECIAL, CONSEQUENTIAL, OR PUNITIVE DAMAGES, INCLUDING LOSS OF PROFITS, DATA, OR USE, EVEN IF ADVISED OF THE POSSIBILITY.</p>
                        <p>Our total liability shall not exceed the amount you paid us in the past 12 months.</p>
                    </div>
                </div>

                <div class="accordion-item">
                    <div class="accordion-header" onclick="toggleAccordion(this)">
                        <h3>
                            <i class="fas fa-user-shield"></i>
                            Third-Party Content
                        </h3>
                        <i class="fas fa-chevron-down"></i>
                    </div>
                    <div class="accordion-content">
                        <p>Our platform may contain links to third-party websites or services. We are not responsible for the content, accuracy, or practices of these third parties.</p>
                    </div>
                </div>

                <div class="accordion-item">
                    <div class="accordion-header" onclick="toggleAccordion(this)">
                        <h3>
                            <i class="fas fa-clock"></i>
                            Availability
                        </h3>
                        <i class="fas fa-chevron-down"></i>
                    </div>
                    <div class="accordion-content">
                        <p>We strive for 99.9% uptime but do not guarantee uninterrupted access. We may suspend access for maintenance, updates, or emergencies.</p>
                    </div>
                </div>
            </div>

            <!-- Information Box -->
            <div class="info-box">
                <div class="info-icon">
                    <i class="fas fa-info"></i>
                </div>
                <div class="warning-content">
                    <h4>📋 Your Responsibility</h4>
                    <p>You are responsible for:</p>
                    <ul style="margin-left: 20px; color: var(--text-gray-color);">
                        <li>Verifying all information with your healthcare provider</li>
                        <li>Seeking emergency care when needed</li>
                        <li>Maintaining the confidentiality of your account</li>
                        <li>Complying with all applicable laws and regulations</li>
                    </ul>
                </div>
            </div>

            <!-- Success Box -->
            <div class="success-box">
                <div class="success-icon">
                    <i class="fas fa-check"></i>
                </div>
                <div class="warning-content">
                    <h4>✅ What We Do Well</h4>
                    <p>We provide secure, reliable tools to help you manage your healthcare information. Our platform is HIPAA-compliant and designed with your privacy in mind.</p>
                </div>
            </div>

            <!-- Contact Card -->
            <div class="contact-card">
                <div class="contact-content">
                    <div class="contact-info">
                        <h3>Have Questions?</h3>
                        <p>Our team is here to help you understand our disclaimers and how they apply to you.</p>
                        <div class="badge-container" style="margin-top: 20px;">
                            <span class="badge badge-success" style="background: rgba(255,255,255,0.2); color: white; border-color: white;">
                                <i class="fas fa-envelope"></i> support@caresuite.com
                            </span>
                        </div>
                    </div>
                    <div class="contact-details">
                        <div class="contact-detail-item">
                            <div class="contact-detail-icon">
                                <i class="fas fa-phone-alt"></i>
                            </div>
                            <div class="contact-detail-text">
                                <h4>Phone Support</h4>
                                <p>1-800-555-0123</p>
                            </div>
                        </div>
                        <div class="contact-detail-item">
                            <div class="contact-detail-icon">
                                <i class="fas fa-envelope"></i>
                            </div>
                            <div class="contact-detail-text">
                                <h4>Email</h4>
                                <p>legal@caresuite.com</p>
                            </div>
                        </div>
                        <div class="contact-detail-item">
                            <div class="contact-detail-icon">
                                <i class="fas fa-map-marker-alt"></i>
                            </div>
                            <div class="contact-detail-text">
                                <h4>Address</h4>
                                <p>123 Healthcare Blvd, SF, CA 94105</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Last Updated -->
            <div style="text-align: center; margin-top: 40px; padding: 20px; border-top: 1px solid var(--border-color);">
                <p class="text-muted">
                    <i class="fas fa-calendar-alt me-2"></i>
                    Last Updated: March 1, 2026 | Version 2.1
                </p>
                <p class="text-muted" style="font-size: 0.9rem;">
                    By using CareSuite, you acknowledge that you have read and understood this disclaimer.
                </p>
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
                    <li><a href="disclaimer.jsp">Disclaimer</a></li>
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
        // Theme Toggle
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

        // Accordion
        function toggleAccordion(header) {
            header.classList.toggle('active');
            const content = header.nextElementSibling;
            content.classList.toggle('show');
        }

        // Initialize
        document.addEventListener('DOMContentLoaded', () => {
            initTheme();
            initMobileMenu();
        });
    </script>
</body>
</html>