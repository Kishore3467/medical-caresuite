<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - HIPAA Compliance</title>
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
            --primary-light: rgba(140, 179, 105, 0.15);
            --primary-glow: rgba(140, 179, 105, 0.3);
            --secondary: #4299e1;
            --secondary-light: rgba(66, 153, 225, 0.1);
            --accent: #9f7aea;
            --accent-light: rgba(159, 122, 234, 0.1);
            --success: #10b981;
            --success-light: rgba(16, 185, 129, 0.1);
            --warning: #f59e0b;
            --warning-light: rgba(245, 158, 11, 0.1);
            --danger: #ef4444;
            --danger-light: rgba(239, 68, 68, 0.1);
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
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1.5rem;
        }

        /* Typography */
        h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 3.5rem;
            font-weight: 800;
            margin-bottom: 1rem;
            background: linear-gradient(135deg, var(--primary), var(--secondary), #764ba2);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: gradientShift 8s ease infinite;
            background-size: 200% 200%;
        }

        @keyframes gradientShift {
            0%, 100% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
        }

        h2 {
            font-family: 'Poppins', sans-serif;
            font-size: 2.2rem;
            font-weight: 700;
            margin: 2.5rem 0 1.5rem;
            color: var(--text-color);
            position: relative;
            display: inline-block;
        }

        h2:after {
            content: '';
            position: absolute;
            bottom: -10px;
            left: 0;
            width: 80px;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--secondary));
            border-radius: 2px;
        }

        h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.4rem;
            font-weight: 600;
            margin: 1.5rem 0 1rem;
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

        /* HIPAA Hero */
        .hipaa-hero {
            position: relative;
            padding: 100px 0 80px;
            background: #8cb369 ;
            overflow: hidden;
        }

        .hipaa-hero:before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: url('data:image/svg+xml,<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100" opacity="0.1"><path d="M50 15 L61 40 L88 44 L67 62 L72 90 L50 75 L28 90 L33 62 L12 44 L39 40 Z" fill="white"/></svg>');
            background-size: 100px;
            animation: float 20s linear infinite;
        }

        .hipaa-hero:after {
            content: 'HIPAA';
            position: absolute;
            font-size: 200px;
            font-weight: 800;
            opacity: 0.03;
            right: 5%;
            bottom: -50px;
            color: white;
            transform: rotate(-10deg);
            white-space: nowrap;
        }

        .hipaa-hero-content {
            position: relative;
            z-index: 2;
            text-align: center;
            color: white;
        }

        .hipaa-hero h1 {
            color: white;
            background: none;
            -webkit-text-fill-color: white;
            font-size: 4rem;
            margin-bottom: 1rem;
            text-shadow: 0 2px 20px rgba(0,0,0,0.3);
        }

        .hipaa-hero p {
            color: rgba(255, 255, 255, 0.9);
            font-size: 1.3rem;
            max-width: 800px;
            margin: 0 auto;
        }

        .hero-badge {
            display: inline-block;
            background: rgba(255, 255, 255, 0.15);
            backdrop-filter: blur(10px);
            padding: 10px 30px;
            border-radius: 50px;
            font-size: 1rem;
            margin-bottom: 30px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            color: white;
            font-weight: 600;
            letter-spacing: 1px;
        }

        .hero-badge i {
            margin-right: 10px;
            color: var(--primary);
        }

        /* Certification Badges */
        .certification-bar {
            background: var(--surface-color);
            border-bottom: 1px solid var(--border-color);
            padding: 30px 0;
        }

        .cert-grid {
            display: flex;
            justify-content: space-around;
            align-items: center;
            flex-wrap: wrap;
            gap: 30px;
        }

        .cert-item {
            text-align: center;
            transition: all 0.3s ease;
        }

        .cert-item:hover {
            transform: translateY(-5px);
        }

        .cert-icon {
            width: 80px;
            height: 80px;
            background: var(--primary-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 2rem;
            color: var(--primary);
            border: 2px solid transparent;
            transition: all 0.3s ease;
        }

        .cert-item:hover .cert-icon {
            border-color: var(--primary);
            transform: scale(1.1);
        }

        .cert-item h4 {
            font-size: 1rem;
            margin-bottom: 5px;
        }

        .cert-item p {
            font-size: 0.8rem;
            margin-bottom: 0;
        }

        /* Stats Section */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin: 50px 0;
        }

        .stat-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .stat-card:before {
            content: '';
            position: absolute;
            top: -50%;
            left: -50%;
            width: 200%;
            height: 200%;
            background: radial-gradient(circle, var(--primary-light), transparent);
            opacity: 0;
            transition: opacity 0.5s ease;
        }

        .stat-card:hover:before {
            opacity: 0.3;
        }

        .stat-card:hover {
            transform: translateY(-10px);
            box-shadow: var(--shadow-xl);
            border-color: var(--primary);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            background: var(--primary-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            font-size: 2rem;
            color: var(--primary);
            position: relative;
            z-index: 2;
            transition: all 0.3s ease;
        }

        .stat-card:hover .stat-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(360deg);
        }

        .stat-value {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--primary);
            margin-bottom: 10px;
            position: relative;
            z-index: 2;
        }

        .stat-label {
            color: var(--text-gray-color);
            font-size: 0.95rem;
            position: relative;
            z-index: 2;
        }

        /* Pillars Section */
        .pillars-section {
            margin: 60px 0;
        }

        .pillars-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 30px;
        }

        .pillar-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 30px;
            padding: 40px 30px;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            position: relative;
            overflow: hidden;
        }

        .pillar-card:hover {
            transform: translateY(-15px) scale(1.02);
            box-shadow: var(--shadow-xl);
            border-color: var(--primary);
        }

        .pillar-card:after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--secondary), var(--accent));
            transform: translateX(-100%);
            transition: transform 0.6s ease;
        }

        .pillar-card:hover:after {
            transform: translateX(0);
        }

        .pillar-icon {
            width: 90px;
            height: 90px;
            background: var(--primary-light);
            border-radius: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 30px;
            font-size: 2.5rem;
            color: var(--primary);
            transition: all 0.4s ease;
        }

        .pillar-card:hover .pillar-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
            border-radius: 20px;
        }

        .pillar-card h3 {
            font-size: 1.6rem;
            margin-bottom: 20px;
        }

        .pillar-card p {
            margin-bottom: 25px;
        }

        .pillar-list {
            list-style: none;
            padding: 0;
        }

        .pillar-list li {
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 12px;
            color: var(--text-gray-color);
        }

        .pillar-list li i {
            color: var(--primary);
            font-size: 1rem;
        }

        /* Security Measures */
        .security-section {
            margin: 60px 0;
        }

        .security-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
        }

        .security-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            display: flex;
            align-items: flex-start;
            gap: 20px;
            transition: all 0.3s ease;
        }

        .security-item:hover {
            transform: translateX(10px);
            border-color: var(--primary);
            box-shadow: var(--shadow-lg);
        }

        .security-icon {
            width: 60px;
            height: 60px;
            background: var(--primary-light);
            border-radius: 16px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.8rem;
            color: var(--primary);
            flex-shrink: 0;
            transition: all 0.3s ease;
        }

        .security-item:hover .security-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
        }

        .security-content {
            flex: 1;
        }

        .security-content h4 {
            font-size: 1.2rem;
            margin-bottom: 10px;
        }

        .security-content p {
            margin-bottom: 0;
            font-size: 0.95rem;
        }

        .security-tag {
            display: inline-block;
            padding: 4px 12px;
            background: var(--success-light);
            color: var(--success);
            border-radius: 20px;
            font-size: 0.75rem;
            font-weight: 600;
            margin-top: 10px;
        }

        /* BAA Section */
        .baa-section {
            background: linear-gradient(135deg, var(--primary-light), var(--secondary-light));
            border-radius: 40px;
            padding: 50px;
            margin: 60px 0;
            border: 1px solid var(--border-color);
        }

        .baa-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 50px;
            align-items: center;
        }

        .baa-text h2 {
            margin-top: 0;
        }

        .baa-text h2:after {
            left: 0;
        }

        .baa-features {
            list-style: none;
            padding: 0;
            margin: 30px 0;
        }

        .baa-features li {
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .baa-features li i {
            width: 30px;
            height: 30px;
            background: var(--success);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
        }

        .baa-card {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 30px;
            padding: 40px;
            box-shadow: var(--shadow-xl);
        }

        .baa-card h4 {
            font-size: 1.3rem;
            margin-bottom: 20px;
            color: var(--primary);
        }

        .baa-card .price {
            font-size: 2.5rem;
            font-weight: 800;
            color: var(--text-color);
            margin-bottom: 20px;
        }

        .baa-card .price small {
            font-size: 1rem;
            font-weight: 400;
            color: var(--text-gray-color);
        }

        .baa-btn {
            width: 100%;
            padding: 15px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 12px;
            font-weight: 600;
            font-size: 1.1rem;
            cursor: pointer;
            transition: all 0.3s ease;
            margin-top: 20px;
        }

        .baa-btn:hover {
            background: var(--primary-hover);
            transform: translateY(-3px);
            box-shadow: var(--shadow-lg);
        }

        /* Compliance Checklist */
        .checklist-section {
            margin: 60px 0;
        }

        .checklist-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .checklist-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 15px;
            transition: all 0.3s ease;
        }

        .checklist-item:hover {
            transform: translateY(-5px);
            border-color: var(--success);
            box-shadow: var(--shadow-lg);
        }

        .checklist-icon {
            width: 40px;
            height: 40px;
            background: var(--success-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--success);
            font-size: 1.2rem;
        }

        .checklist-content {
            flex: 1;
        }

        .checklist-content h4 {
            font-size: 1.1rem;
            margin-bottom: 5px;
        }

        .checklist-content p {
            margin-bottom: 0;
            font-size: 0.9rem;
        }

        /* Timeline */
        .timeline-section {
            margin: 60px 0;
            position: relative;
        }

        .timeline-container {
            position: relative;
            padding: 40px 0;
        }

        .timeline-container:before {
            content: '';
            position: absolute;
            left: 50%;
            top: 0;
            bottom: 0;
            width: 4px;
            background: linear-gradient(to bottom, var(--primary), var(--secondary), var(--accent));
            transform: translateX(-50%);
            border-radius: 2px;
        }

        .timeline-item {
            position: relative;
            margin-bottom: 60px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .timeline-item:nth-child(even) {
            flex-direction: row-reverse;
        }

        .timeline-content {
            width: 45%;
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            position: relative;
            transition: all 0.3s ease;
        }

        .timeline-content:hover {
            transform: translateY(-10px);
            border-color: var(--primary);
            box-shadow: var(--shadow-xl);
        }

        .timeline-dot {
            position: absolute;
            left: 50%;
            top: 50%;
            transform: translate(-50%, -50%);
            width: 20px;
            height: 20px;
            background: var(--primary);
            border: 4px solid var(--background-color);
            border-radius: 50%;
            z-index: 2;
            animation: pulse 2s infinite;
        }

        @keyframes pulse {
            0%, 100% { box-shadow: 0 0 0 0 var(--primary-glow); }
            50% { box-shadow: 0 0 20px 10px var(--primary-glow); }
        }

        .timeline-date {
            display: inline-block;
            padding: 6px 15px;
            background: var(--primary-light);
            color: var(--primary);
            border-radius: 30px;
            font-size: 0.8rem;
            font-weight: 600;
            margin-bottom: 15px;
        }

        /* Audit Log Preview */
        .audit-section {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 30px;
            padding: 40px;
            margin: 60px 0;
        }

        .audit-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .audit-title {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .audit-title i {
            font-size: 2rem;
            color: var(--primary);
        }

        .audit-badge {
            padding: 6px 15px;
            background: var(--success-light);
            color: var(--success);
            border-radius: 30px;
            font-size: 0.9rem;
            font-weight: 600;
        }

        .audit-log {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            font-family: monospace;
            font-size: 0.9rem;
            max-height: 300px;
            overflow-y: auto;
        }

        .audit-entry {
            padding: 10px;
            border-bottom: 1px solid var(--border-color);
            display: flex;
            gap: 20px;
        }

        .audit-entry:last-child {
            border-bottom: none;
        }

        .audit-time {
            color: var(--primary);
            font-weight: 600;
            min-width: 80px;
        }

        .audit-action {
            flex: 1;
            color: var(--text-gray-color);
        }

        .audit-user {
            color: var(--secondary);
            min-width: 120px;
        }

        /* Training Section */
        .training-section {
            margin: 60px 0;
        }

        .training-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 25px;
        }

        .training-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 30px;
            text-align: center;
            transition: all 0.3s ease;
        }

        .training-card:hover {
            transform: translateY(-10px);
            border-color: var(--primary);
            box-shadow: var(--shadow-xl);
        }

        .training-icon {
            width: 80px;
            height: 80px;
            background: var(--primary-light);
            border-radius: 30px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            font-size: 2rem;
            color: var(--primary);
            transition: all 0.3s ease;
        }

        .training-card:hover .training-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
        }

        .training-card h4 {
            font-size: 1.2rem;
            margin-bottom: 15px;
        }

        .training-card p {
            font-size: 0.95rem;
            margin-bottom: 20px;
        }

        .training-progress {
            height: 8px;
            background: var(--border-color);
            border-radius: 4px;
            overflow: hidden;
            margin: 15px 0;
        }

        .progress-bar {
            height: 100%;
            background: var(--primary);
            border-radius: 4px;
            transition: width 1s ease;
        }

        /* Breach Notification */
        .breach-section {
            background: var(--danger-light);
            border: 1px solid var(--danger);
            border-radius: 20px;
            padding: 30px;
            margin: 40px 0;
            display: flex;
            align-items: center;
            gap: 30px;
        }

        .breach-icon {
            width: 70px;
            height: 70px;
            background: var(--danger);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
            flex-shrink: 0;
        }

        .breach-content {
            flex: 1;
        }

        .breach-content h4 {
            color: var(--danger);
            font-size: 1.3rem;
            margin-bottom: 10px;
        }

        .breach-content p {
            margin-bottom: 0;
        }

        /* Contact Section */
        .contact-section {
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            border-radius: 40px;
            padding: 60px;
            margin: 60px 0;
            color: white;
        }

        .contact-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 50px;
            align-items: center;
        }

        .contact-info h2 {
            color: white;
            margin-top: 0;
        }

        .contact-info h2:after {
            background: white;
        }

        .contact-info p {
            color: rgba(255,255,255,0.9);
        }

        .contact-details {
            background: rgba(255,255,255,0.1);
            backdrop-filter: blur(10px);
            border-radius: 30px;
            padding: 40px;
            border: 1px solid rgba(255,255,255,0.2);
        }

        .contact-item {
            display: flex;
            align-items: center;
            gap: 20px;
            margin-bottom: 30px;
        }

        .contact-item:last-child {
            margin-bottom: 0;
        }

        .contact-item-icon {
            width: 60px;
            height: 60px;
            background: rgba(255,255,255,0.2);
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
        }

        .contact-item-text h4 {
            color: white;
            font-size: 1.1rem;
            margin-bottom: 5px;
        }

        .contact-item-text p {
            color: rgba(255,255,255,0.8);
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
            width: 55px;
            height: 55px;
            border-radius: 50%;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);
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
            h1 {
                font-size: 3rem;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .pillars-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .security-grid {
                grid-template-columns: 1fr;
            }
            
            .baa-content {
                grid-template-columns: 1fr;
            }
            
            .checklist-grid {
                grid-template-columns: 1fr;
            }
            
            .training-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .contact-grid {
                grid-template-columns: 1fr;
            }
            
            .footer-grid-elite {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .timeline-container:before {
                left: 30px;
            }
            
            .timeline-item {
                flex-direction: column !important;
                align-items: flex-start;
                margin-left: 50px;
            }
            
            .timeline-content {
                width: 100%;
            }
            
            .timeline-dot {
                left: -20px;
                top: 50%;
                transform: translateY(-50%);
            }
        }

        @media (max-width: 768px) {
            h1 {
                font-size: 2.5rem;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .pillars-grid {
                grid-template-columns: 1fr;
            }
            
            .training-grid {
                grid-template-columns: 1fr;
            }
            
            .footer-grid-elite {
                grid-template-columns: 1fr;
            }
            
            .footer-bottom-elite {
                flex-direction: column;
                text-align: center;
                gap: 20px;
            }
            
            .breach-section {
                flex-direction: column;
                text-align: center;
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

    <!-- HIPAA Hero -->
    <section class="hipaa-hero">
        <div class="container">
            <div class="hipaa-hero-content">
                <span class="hero-badge">
                    <i class="fas fa-shield-alt"></i>
                    HITRUST CERTIFIED · HIPAA COMPLIANT
                </span>
                <h1>Enterprise-Grade HIPAA Compliance</h1>
                <p>Your patient data is protected by the highest standards of security and privacy. We're not just compliant — we're committed.</p>
            </div>
        </div>
    </section>

    <!-- Certification Bar -->
    <section class="certification-bar">
        <div class="container">
            <div class="cert-grid">
                <div class="cert-item">
                    <div class="cert-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <h4>HIPAA Certified</h4>
                    <p>Full Compliance</p>
                </div>
                <div class="cert-item">
                    <div class="cert-icon">
                        <i class="fas fa-certificate"></i>
                    </div>
                    <h4>HITRUST CSF</h4>
                    <p>Certified</p>
                </div>
                <div class="cert-item">
                    <div class="cert-icon">
                        <i class="fas fa-lock"></i>
                    </div>
                    <h4>SOC 2 Type II</h4>
                    <p>Audited Annually</p>
                </div>
                <div class="cert-item">
                    <div class="cert-icon">
                        <i class="fas fa-check-double"></i>
                    </div>
                    <h4>ISO 27001</h4>
                    <p>Information Security</p>
                </div>
                <div class="cert-item">
                    <div class="cert-icon">
                        <i class="fas fa-flag-usa"></i>
                    </div>
                    <h4>US-Based</h4>
                    <p>Data Centers</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Stats Section -->
    <section class="disclaimer-content">
        <div class="container">
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-shield-alt"></i>
                    </div>
                    <div class="stat-value">100%</div>
                    <div class="stat-label">HIPAA Compliance</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-database"></i>
                    </div>
                    <div class="stat-value">256-bit</div>
                    <div class="stat-label">Encryption</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-value">99.99%</div>
                    <div class="stat-label">Uptime SLA</div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon">
                        <i class="fas fa-user-check"></i>
                    </div>
                    <div class="stat-value">24/7</div>
                    <div class="stat-label">Security Monitoring</div>
                </div>
            </div>

            <!-- HIPAA Pillars -->
            <h2>The Three Pillars of HIPAA Compliance</h2>
            <div class="pillars-section">
                <div class="pillars-grid">
                    <div class="pillar-card">
                        <div class="pillar-icon">
                            <i class="fas fa-shield-virus"></i>
                        </div>
                        <h3>Administrative Safeguards</h3>
                        <p>Policies and procedures that manage the selection and execution of security measures.</p>
                        <ul class="pillar-list">
                            <li><i class="fas fa-check-circle"></i> Security Management Process</li>
                            <li><i class="fas fa-check-circle"></i> Assigned Security Responsibility</li>
                            <li><i class="fas fa-check-circle"></i> Workforce Security</li>
                            <li><i class="fas fa-check-circle"></i> Information Access Management</li>
                            <li><i class="fas fa-check-circle"></i> Security Awareness Training</li>
                            <li><i class="fas fa-check-circle"></i> Contingency Planning</li>
                        </ul>
                    </div>

                    <div class="pillar-card">
                        <div class="pillar-icon">
                            <i class="fas fa-microchip"></i>
                        </div>
                        <h3>Physical Safeguards</h3>
                        <p>Protection of electronic systems, equipment, and data from physical threats.</p>
                        <ul class="pillar-list">
                            <li><i class="fas fa-check-circle"></i> Facility Access Controls</li>
                            <li><i class="fas fa-check-circle"></i> Workstation Security</li>
                            <li><i class="fas fa-check-circle"></i> Device and Media Controls</li>
                            <li><i class="fas fa-check-circle"></i> Biometric Authentication</li>
                            <li><i class="fas fa-check-circle"></i> 24/7 Surveillance</li>
                            <li><i class="fas fa-check-circle"></i> Disaster Recovery</li>
                        </ul>
                    </div>

                    <div class="pillar-card">
                        <div class="pillar-icon">
                            <i class="fas fa-network-wired"></i>
                        </div>
                        <h3>Technical Safeguards</h3>
                        <p>Technology and policies that protect data and control access to it.</p>
                        <ul class="pillar-list">
                            <li><i class="fas fa-check-circle"></i> Access Control (RBAC)</li>
                            <li><i class="fas fa-check-circle"></i> Audit Controls</li>
                            <li><i class="fas fa-check-circle"></i> Integrity Controls</li>
                            <li><i class="fas fa-check-circle"></i> Person/Entity Authentication</li>
                            <li><i class="fas fa-check-circle"></i> Transmission Security</li>
                            <li><i class="fas fa-check-circle"></i> Encryption & Decryption</li>
                        </ul>
                    </div>
                </div>
            </div>

            <!-- Security Measures -->
            <h2>Our Security Measures</h2>
            <div class="security-section">
                <div class="security-grid">
                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-lock"></i>
                        </div>
                        <div class="security-content">
                            <h4>End-to-End Encryption</h4>
                            <p>AES-256 encryption for data at rest and TLS 1.3 for data in transit. All PHI is encrypted before storage.</p>
                            <span class="security-tag">AES-256 · TLS 1.3</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-fingerprint"></i>
                        </div>
                        <div class="security-content">
                            <h4>Multi-Factor Authentication</h4>
                            <p>MFA required for all provider accounts. Supports biometric, SMS, email, and authenticator apps.</p>
                            <span class="security-tag">MFA Required</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-history"></i>
                        </div>
                        <div class="security-content">
                            <h4>Audit Logs</h4>
                            <p>Complete audit trails of all access to PHI. Who viewed what, when, and from where.</p>
                            <span class="security-tag">6-Year Retention</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-user-secret"></i>
                        </div>
                        <div class="security-content">
                            <h4>Role-Based Access Control</h4>
                            <p>Granular permissions based on user roles. Principle of least privilege enforced.</p>
                            <span class="security-tag">RBAC</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-cloud-upload-alt"></i>
                        </div>
                        <div class="security-content">
                            <h4>Secure Backups</h4>
                            <p>Geographically redundant, encrypted backups with point-in-time recovery.</p>
                            <span class="security-tag">30-Day Retention</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-bug"></i>
                        </div>
                        <div class="security-content">
                            <h4>Penetration Testing</h4>
                            <p>Regular third-party penetration testing and vulnerability assessments.</p>
                            <span class="security-tag">Quarterly Tests</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-chart-line"></i>
                        </div>
                        <div class="security-content">
                            <h4>24/7 Monitoring</h4>
                            <p>Real-time security monitoring with automated threat detection and alerting.</p>
                            <span class="security-tag">SIEM · IDS/IPS</span>
                        </div>
                    </div>

                    <div class="security-item">
                        <div class="security-icon">
                            <i class="fas fa-file-signature"></i>
                        </div>
                        <div class="security-content">
                            <h4>Business Associate Agreements</h4>
                            <p>All vendors sign BAAs and undergo security reviews before accessing PHI.</p>
                            <span class="security-tag">BAA Required</span>
                        </div>
                    </div>
                </div>
            </div>

            <!-- BAA Section -->
            <div class="baa-section">
                <div class="baa-content">
                    <div class="baa-text">
                        <h2>Business Associate Agreement</h2>
                        <p>As your Business Associate, we sign a comprehensive BAA that outlines our responsibilities for protecting PHI. We're not just a vendor — we're a partner in compliance.</p>
                        
                        <ul class="baa-features">
                            <li><i class="fas fa-check"></i> HIPAA-compliant contract</li>
                            <li><i class="fas fa-check"></i> Clear breach notification procedures</li>
                            <li><i class="fas fa-check"></i> Defined permitted uses of PHI</li>
                            <li><i class="fas fa-check"></i> Subcontractor obligations</li>
                            <li><i class="fas fa-check"></i> Indemnification terms</li>
                            <li><i class="fas fa-check"></i> 6-year record retention</li>
                        </ul>
                    </div>

                    <div class="baa-card">
                        <h4>Ready to sign a BAA?</h4>
                        <div class="price">Free <small>with any paid plan</small></div>
                        <p>All paid CareSuite plans include a signed BAA. We'll work with your legal team to ensure all requirements are met.</p>
                        <button class="baa-btn" onclick="requestBAA()">
                            <i class="fas fa-file-contract me-2"></i>Request BAA
                        </button>
                        <p style="margin-top: 15px; font-size: 0.8rem; text-align: center;">Enterprise customers receive customized BAAs</p>
                    </div>
                </div>
            </div>

            <!-- Compliance Checklist -->
            <h2>HIPAA Compliance Checklist</h2>
            <div class="checklist-section">
                <div class="checklist-grid">
                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Privacy Rule</h4>
                            <p>Complete implementation of patient privacy protections</p>
                        </div>
                    </div>

                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Security Rule</h4>
                            <p>Administrative, physical, and technical safeguards in place</p>
                        </div>
                    </div>

                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Breach Notification Rule</h4>
                            <p>48-hour breach notification protocol established</p>
                        </div>
                    </div>

                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Enforcement Rule</h4>
                            <p>Civil money penalty compliance and investigation procedures</p>
                        </div>
                    </div>

                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Omnibus Rule</h4>
                            <p>Final rule implementing HITECH Act requirements</p>
                        </div>
                    </div>

                    <div class="checklist-item">
                        <div class="checklist-icon">
                            <i class="fas fa-check"></i>
                        </div>
                        <div class="checklist-content">
                            <h4>Minimum Necessary</h4>
                            <p>Enforced access controls and data minimization</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Breach Notification -->
            <div class="breach-section">
                <div class="breach-icon">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div class="breach-content">
                    <h4>Breach Notification Protocol</h4>
                    <p>In the unlikely event of a breach involving unsecured PHI, we notify affected individuals, the HHS Secretary, and (if applicable) media within 60 days as required by the HIPAA Breach Notification Rule. Our average response time is under 48 hours.</p>
                </div>
            </div>

            <!-- Audit Log Preview -->
            <div class="audit-section">
                <div class="audit-header">
                    <div class="audit-title">
                        <i class="fas fa-history"></i>
                        <h3 style="margin: 0;">Live Audit Log Preview</h3>
                    </div>
                    <div class="audit-badge">
                        <i class="fas fa-circle" style="color: var(--success); font-size: 0.5rem; margin-right: 5px;"></i>
                        Real-Time Monitoring
                    </div>
                </div>

                <div class="audit-log">
                    <div class="audit-entry">
                        <span class="audit-time">10:32:45</span>
                        <span class="audit-action">Patient record #P-12345 accessed</span>
                        <span class="audit-user">Dr. Sarah Wilson</span>
                    </div>
                    <div class="audit-entry">
                        <span class="audit-time">10:28:12</span>
                        <span class="audit-action">Lab result #L-6789 viewed</span>
                        <span class="audit-user">Dr. Michael Chen</span>
                    </div>
                    <div class="audit-entry">
                        <span class="audit-time">10:15:33</span>
                        <span class="audit-action">Prescription #RX-1234 created</span>
                        <span class="audit-user">Dr. Emily Brown</span>
                    </div>
                    <div class="audit-entry">
                        <span class="audit-time">09:58:21</span>
                        <span class="audit-action">Export request - 3 records</span>
                        <span class="audit-user">Admin User</span>
                    </div>
                    <div class="audit-entry">
                        <span class="audit-time">09:42:07</span>
                        <span class="audit-action">MFA authentication success</span>
                        <span class="audit-user">john.doe@clinic.com</span>
                    </div>
                </div>
            </div>

            <!-- Training Section -->
            <h2>Security & Compliance Training</h2>
            <div class="training-section">
                <div class="training-grid">
                    <div class="training-card">
                        <div class="training-icon">
                            <i class="fas fa-chalkboard-teacher"></i>
                        </div>
                        <h4>Annual HIPAA Training</h4>
                        <p>All employees complete mandatory HIPAA training annually with quarterly refreshers.</p>
                        <div class="training-progress">
                            <div class="progress-bar" style="width: 100%;"></div>
                        </div>
                        <p class="text-muted" style="font-size: 0.8rem;">100% completion rate</p>
                    </div>

                    <div class="training-card">
                        <div class="training-icon">
                            <i class="fas fa-user-graduate"></i>
                        </div>
                        <h4>Role-Based Training</h4>
                        <p>Specialized training for developers, support staff, and administrators.</p>
                        <div class="training-progress">
                            <div class="progress-bar" style="width: 100%;"></div>
                        </div>
                        <p class="text-muted" style="font-size: 0.8rem;">Quarterly updates</p>
                    </div>

                    <div class="training-card">
                        <div class="training-icon">
                            <i class="fas fa-certificate"></i>
                        </div>
                        <h4>Certification Program</h4>
                        <p>Advanced certification for security team members (CISSP, CISM, HCISPP).</p>
                        <div class="training-progress">
                            <div class="progress-bar" style="width: 85%;"></div>
                        </div>
                        <p class="text-muted" style="font-size: 0.8rem;">85% certified</p>
                    </div>
                </div>
            </div>

            <!-- Compliance Timeline -->
            <h2>Our Compliance Journey</h2>
            <div class="timeline-section">
                <div class="timeline-container">
                    <div class="timeline-item">
                        <div class="timeline-dot"></div>
                        <div class="timeline-content">
                            <span class="timeline-date">2024 - Present</span>
                            <h4>HITRUST CSF Certified</h4>
                            <p>Achieved HITRUST CSF certification, demonstrating the highest level of information protection.</p>
                        </div>
                    </div>

                    <div class="timeline-item">
                        <div class="timeline-dot"></div>
                        <div class="timeline-content">
                            <span class="timeline-date">2023</span>
                            <h4>SOC 2 Type II Audit</h4>
                            <p>Successfully completed SOC 2 Type II audit with zero findings.</p>
                        </div>
                    </div>

                    <div class="timeline-item">
                        <div class="timeline-dot"></div>
                        <div class="timeline-content">
                            <span class="timeline-date">2022</span>
                            <h4>ISO 27001 Certification</h4>
                            <p>Awarded ISO 27001 certification for information security management.</p>
                        </div>
                    </div>

                    <div class="timeline-item">
                        <div class="timeline-dot"></div>
                        <div class="timeline-content">
                            <span class="timeline-date">2021</span>
                            <h4>Initial HIPAA Compliance</h4>
                            <p>Completed gap analysis and implemented comprehensive HIPAA compliance program.</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Contact Section -->
            <div class="contact-section">
                <div class="contact-grid">
                    <div class="contact-info">
                        <h2>Questions About Compliance?</h2>
                        <p>Our compliance team is available to discuss your specific requirements, review our certifications, or help you understand how we protect your data.</p>
                        <p style="margin-top: 20px;">We typically respond to compliance inquiries within 2-4 hours.</p>
                    </div>

                    <div class="contact-details">
                        <div class="contact-item">
                            <div class="contact-item-icon">
                                <i class="fas fa-envelope"></i>
                            </div>
                            <div class="contact-item-text">
                                <h4>Email</h4>
                                <p>compliance@caresuite.com</p>
                            </div>
                        </div>

                        <div class="contact-item">
                            <div class="contact-item-icon">
                                <i class="fas fa-phone-alt"></i>
                            </div>
                            <div class="contact-item-text">
                                <h4>Phone</h4>
                                <p>1-888-HIPAA-123</p>
                            </div>
                        </div>

                        <div class="contact-item">
                            <div class="contact-item-icon">
                                <i class="fas fa-file-pdf"></i>
                            </div>
                            <div class="contact-item-text">
                                <h4>Documentation</h4>
                                <p>Request our compliance package</p>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Last Updated -->
            <div style="text-align: center; margin-top: 40px; padding: 20px; border-top: 1px solid var(--border-color);">
                <p class="text-muted">
                    <i class="fas fa-calendar-alt me-2"></i>
                    Last Updated: March 15, 2024 | Version 3.2
                </p>
                <p class="text-muted" style="font-size: 0.9rem;">
                    CareSuite maintains continuous compliance with all HIPAA rules and regulations. This page is reviewed and updated quarterly.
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

        // Request BAA
        function requestBAA() {
            showNotification('BAA request sent to compliance team. You will receive a response within 2-4 hours.');
        }

        // Show Notification
        function showNotification(message) {
            const notification = document.createElement('div');
            notification.className = 'care-suite-notification';
            notification.textContent = message;
            notification.style.cssText = `
                position: fixed;
                top: 20px;
                right: 20px;
                background: linear-gradient(135deg, var(--primary), var(--secondary));
                color: white;
                padding: 12px 20px;
                border-radius: 8px;
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
                z-index: 1000;
                font-weight: 500;
                animation: slideIn 0.3s ease;
                font-family: 'Inter', sans-serif;
            `;

            document.body.appendChild(notification);

            setTimeout(() => {
                notification.style.animation = 'slideOut 0.3s ease';
                setTimeout(() => {
                    if (document.body.contains(notification)) {
                        document.body.removeChild(notification);
                    }
                }, 300);
            }, 3000);
        }

        // Initialize
        document.addEventListener('DOMContentLoaded', () => {
            initTheme();
            initMobileMenu();
        });
    </script>
</body>
</html>