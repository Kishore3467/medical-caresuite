<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Cookie Policy</title>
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
            --secondary: #4299e1;
            --secondary-light: rgba(66, 153, 225, 0.1);
            --accent: #9f7aea;
            --accent-light: rgba(159, 122, 234, 0.1);
            --warning: #f59e0b;
            --warning-light: rgba(245, 158, 11, 0.1);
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
            background: linear-gradient(135deg, var(--primary), var(--secondary), var(--accent));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
            animation: gradientShift 8s ease infinite;
        }

        @keyframes gradientShift {
            0%, 100% { background-position: 0% 50%; }
            50% { background-position: 100% 50%; }
        }

        h2 {
            font-family: 'Poppins', sans-serif;
            font-size: 2rem;
            font-weight: 700;
            margin: 2.5rem 0 1.5rem;
            color: var(--text-color);
            position: relative;
            display: inline-block;
        }

        h2:after {
            content: '';
            position: absolute;
            bottom: -8px;
            left: 0;
            width: 80px;
            height: 4px;
            background: linear-gradient(90deg, var(--primary), var(--secondary), var(--accent));
            border-radius: 2px;
            animation: widthPulse 3s ease infinite;
        }

        @keyframes widthPulse {
            0%, 100% { width: 80px; }
            50% { width: 120px; }
        }

        h3 {
            font-family: 'Poppins', sans-serif;
            font-size: 1.3rem;
            font-weight: 600;
            margin: 1.5rem 0 1rem;
            color: var(--text-color);
            display: flex;
            align-items: center;
            gap: 10px;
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

        /* Cookie Hero */
        .cookie-hero {
            position: relative;
            padding: 80px 0 60px;
            background: #8cb369 ;
            overflow: hidden;
        }

        .cookie-hero:before {
            content: '🍪';
            position: absolute;
            font-size: 200px;
            opacity: 0.1;
            right: 10%;
            top: 50%;
            transform: translateY(-50%);
            animation: rotate 20s linear infinite;
        }

        .cookie-hero:after {
            content: '🍪';
            position: absolute;
            font-size: 150px;
            opacity: 0.1;
            left: 5%;
            bottom: -20px;
            animation: bounce 3s ease-in-out infinite;
        }

        @keyframes rotate {
            from { transform: translateY(-50%) rotate(0deg); }
            to { transform: translateY(-50%) rotate(360deg); }
        }

        @keyframes bounce {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-20px); }
        }

        .cookie-hero-content {
            position: relative;
            z-index: 2;
            text-align: center;
            color: white;
        }

        .cookie-hero h1 {
            color: white;
            background: none;
            -webkit-text-fill-color: white;
            font-size: 3.5rem;
            margin-bottom: 1rem;
            text-shadow: 0 2px 10px rgba(0,0,0,0.2);
        }

        .cookie-hero p {
            color: rgba(255, 255, 255, 0.9);
            font-size: 1.2rem;
            max-width: 700px;
            margin: 0 auto;
        }

        .hero-badge {
            display: inline-block;
            background: rgba(255, 255, 255, 0.2);
            backdrop-filter: blur(10px);
            padding: 8px 25px;
            border-radius: 40px;
            font-size: 1rem;
            margin-bottom: 20px;
            border: 1px solid rgba(255, 255, 255, 0.3);
            color: white;
        }

        .hero-badge i {
            margin-right: 8px;
        }

        /* Cookie Stats */
        .cookie-stats {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin: -30px 0 40px;
            position: relative;
            z-index: 10;
        }

        .stat-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 20px;
            padding: 25px;
            text-align: center;
            box-shadow: var(--shadow-lg);
            transition: all 0.3s ease;
            backdrop-filter: blur(10px);
        }

        .stat-card:hover {
            transform: translateY(-10px);
            border-color: var(--primary);
            box-shadow: var(--shadow-xl);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, var(--primary-light), var(--secondary-light));
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 15px;
            font-size: 1.8rem;
            color: var(--primary);
            transition: all 0.3s ease;
        }

        .stat-card:hover .stat-icon {
            transform: scale(1.1) rotate(360deg);
            background: var(--primary);
            color: white;
        }

        .stat-value {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 5px;
        }

        .stat-label {
            color: var(--text-gray-color);
            font-size: 0.9rem;
        }

        /* Cookie Types Grid */
        .cookie-types {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 25px;
            margin: 40px 0;
        }

        .cookie-card {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            padding: 30px;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            position: relative;
            overflow: hidden;
        }

        .cookie-card:hover {
            transform: translateY(-10px) scale(1.02);
            box-shadow: var(--shadow-xl);
            border-color: var(--primary);
        }

        .cookie-card:before {
            content: '';
            position: absolute;
            top: -50%;
            right: -50%;
            width: 200px;
            height: 200px;
            background: radial-gradient(circle, var(--primary-light), transparent);
            border-radius: 50%;
            opacity: 0;
            transition: opacity 0.4s ease;
        }

        .cookie-card:hover:before {
            opacity: 0.5;
        }

        .cookie-icon {
            width: 70px;
            height: 70px;
            background: var(--primary-light);
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 25px;
            font-size: 2rem;
            color: var(--primary);
            transition: all 0.4s ease;
            position: relative;
            z-index: 2;
        }

        .cookie-card:hover .cookie-icon {
            background: var(--primary);
            color: white;
            transform: scale(1.1) rotate(5deg);
        }

        .cookie-card h3 {
            margin-bottom: 15px;
            position: relative;
            z-index: 2;
        }

        .cookie-card p {
            margin-bottom: 20px;
            position: relative;
            z-index: 2;
        }

        .cookie-tag {
            display: inline-block;
            padding: 6px 15px;
            border-radius: 30px;
            font-size: 0.8rem;
            font-weight: 600;
            position: relative;
            z-index: 2;
        }

        .tag-essential { background: var(--success-light); color: var(--success); }
        .tag-functional { background: var(--secondary-light); color: var(--secondary); }
        .tag-analytics { background: var(--accent-light); color: var(--accent); }
        .tag-marketing { background: var(--warning-light); color: var(--warning); }

        /* Cookie Table */
        .cookie-table-container {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            padding: 30px;
            margin: 40px 0;
            overflow-x: auto;
            box-shadow: var(--shadow-lg);
        }

        .cookie-table {
            width: 100%;
            border-collapse: collapse;
        }

        .cookie-table th {
            text-align: left;
            padding: 15px;
            background: var(--background-color);
            color: var(--text-color);
            font-weight: 600;
            border-bottom: 2px solid var(--primary);
        }

        .cookie-table td {
            padding: 15px;
            border-bottom: 1px solid var(--border-color);
            color: var(--text-gray-color);
        }

        .cookie-table tr {
            transition: all 0.3s ease;
        }

        .cookie-table tr:hover {
            background: var(--background-color);
            transform: scale(1.01);
            box-shadow: var(--shadow-sm);
        }

        .cookie-table .badge {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
        }

        .badge-days {
            background: var(--primary-light);
            color: var(--primary);
        }

        /* Consent Controls */
        .consent-section {
            background: linear-gradient(135deg, var(--primary-light), var(--secondary-light));
            border-radius: 30px;
            padding: 40px;
            margin: 50px 0;
            border: 1px solid var(--border-color);
        }

        .consent-title {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 30px;
        }

        .consent-title i {
            font-size: 2.5rem;
            color: var(--primary);
        }

        .consent-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .consent-item {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 20px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            transition: all 0.3s ease;
        }

        .consent-item:hover {
            transform: translateX(10px);
            border-color: var(--primary);
        }

        .consent-info h4 {
            margin-bottom: 5px;
        }

        .consent-info p {
            margin-bottom: 0;
            font-size: 0.9rem;
        }

        .toggle-switch {
            position: relative;
            width: 60px;
            height: 30px;
            background: var(--border-color);
            border-radius: 30px;
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .toggle-switch.active {
            background: var(--primary);
        }

        .toggle-switch:before {
            content: '';
            position: absolute;
            width: 26px;
            height: 26px;
            background: white;
            border-radius: 50%;
            top: 2px;
            left: 2px;
            transition: all 0.3s ease;
            box-shadow: var(--shadow-md);
        }

        .toggle-switch.active:before {
            left: 32px;
        }

        .toggle-switch.disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        /* Cookie Banner Preview */
        .banner-preview {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 30px;
            margin: 40px 0;
            position: relative;
        }

        .banner-preview h3 {
            margin-top: 0;
        }

        .preview-banner {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 50px;
            padding: 20px 30px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            box-shadow: var(--shadow-lg);
            margin-top: 20px;
        }

        .preview-banner p {
            margin-bottom: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .preview-banner .btn-group {
            display: flex;
            gap: 10px;
        }

        .preview-btn {
            padding: 8px 20px;
            border-radius: 40px;
            border: none;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .preview-btn-primary {
            background: var(--primary);
            color: white;
        }

        .preview-btn-primary:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
        }

        .preview-btn-secondary {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
        }

        .preview-btn-secondary:hover {
            background: var(--border-color);
        }

        /* FAQ Section */
        .faq-section {
            margin: 50px 0;
        }

        .faq-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 20px;
        }

        .faq-item {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 16px;
            padding: 25px;
            transition: all 0.3s ease;
            cursor: pointer;
        }

        .faq-item:hover {
            transform: translateY(-5px);
            border-color: var(--primary);
            box-shadow: var(--shadow-lg);
        }

        .faq-question {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 15px;
        }

        .faq-question h4 {
            margin: 0;
            font-size: 1.1rem;
        }

        .faq-question i {
            color: var(--primary);
            transition: transform 0.3s ease;
        }

        .faq-item:hover .faq-question i {
            transform: rotate(90deg);
        }

        .faq-answer {
            color: var(--text-gray-color);
            max-height: 0;
            overflow: hidden;
            transition: max-height 0.3s ease;
        }

        .faq-item.active .faq-answer {
            max-height: 200px;
            margin-top: 15px;
        }

        /* Settings Panel */
        .settings-panel {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 24px;
            padding: 30px;
            margin: 40px 0;
        }

        .settings-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 30px;
        }

        .settings-actions {
            display: flex;
            gap: 15px;
        }

        .settings-btn {
            padding: 10px 25px;
            border-radius: 40px;
            border: none;
            cursor: pointer;
            font-weight: 500;
            transition: all 0.3s ease;
        }

        .settings-btn-primary {
            background: var(--primary);
            color: white;
        }

        .settings-btn-primary:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
        }

        .settings-btn-secondary {
            background: transparent;
            border: 1px solid var(--border-color);
            color: var(--text-color);
        }

        .settings-btn-secondary:hover {
            background: var(--border-color);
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
            background: linear-gradient(135deg, var(--primary), var(--secondary));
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
            .cookie-stats {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .cookie-types {
                grid-template-columns: repeat(2, 1fr);
            }
            
            .faq-grid {
                grid-template-columns: 1fr;
            }
            
            .consent-grid {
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
            
            .cookie-stats {
                grid-template-columns: 1fr;
                margin-top: 20px;
            }
            
            .cookie-types {
                grid-template-columns: 1fr;
            }
            
            .preview-banner {
                flex-direction: column;
                text-align: center;
                border-radius: 20px;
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

    <!-- Cookie Hero -->
    <section class="cookie-hero">
        <div class="container">
            <div class="cookie-hero-content">
                <span class="hero-badge">
                    <i class="fas fa-cookie-bite"></i>
                    Your Privacy Matters
                </span>
                <h1>Cookie Policy</h1>
                <p>How we use cookies to enhance your experience and protect your privacy</p>
            </div>
        </div>
    </section>

    <!-- Cookie Stats -->
    <div class="container">
        <div class="cookie-stats">
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-cookie"></i>
                </div>
                <div class="stat-value">12</div>
                <div class="stat-label">Total Cookies</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-lock"></i>
                </div>
                <div class="stat-value">4</div>
                <div class="stat-label">Essential</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-chart-line"></i>
                </div>
                <div class="stat-value">5</div>
                <div class="stat-label">Analytics</div>
            </div>
            <div class="stat-card">
                <div class="stat-icon">
                    <i class="fas fa-sliders-h"></i>
                </div>
                <div class="stat-value">30</div>
                <div class="stat-label">Days Duration</div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <section class="disclaimer-content">
        <div class="container">
            <!-- Introduction -->
            <h2>What Are Cookies?</h2>
            <p>Cookies are small text files that are placed on your computer or mobile device when you visit a website. They are widely used to make websites work more efficiently and provide valuable information to website owners. Think of them as your website's memory - they remember your preferences and help personalize your experience.</p>
            
            <div class="info-box" style="background: var(--secondary-light); border-left-color: var(--secondary);">
                <div class="info-icon" style="background: var(--secondary);">
                    <i class="fas fa-info"></i>
                </div>
                <div class="warning-content">
                    <h4 style="color: var(--secondary);">🍪 Cookie Facts</h4>
                    <p>Cookies cannot carry viruses, install malware, or access your hard drive. They're just text files - completely harmless and essential for modern web browsing.</p>
                </div>
            </div>

            <!-- Cookie Types -->
            <h2>Types of Cookies We Use</h2>
            <div class="cookie-types">
                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-lock"></i>
                    </div>
                    <h3>Essential Cookies</h3>
                    <p>Required for the basic functionality of our platform. These cookies enable core features like security, authentication, and network management.</p>
                    <span class="cookie-tag tag-essential">Always Active</span>
                </div>

                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-paint-brush"></i>
                    </div>
                    <h3>Functional Cookies</h3>
                    <p>Remember your preferences and choices to provide enhanced, personalized features like language preferences and dashboard layout.</p>
                    <span class="cookie-tag tag-functional">Optional</span>
                </div>

                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-chart-bar"></i>
                    </div>
                    <h3>Analytics Cookies</h3>
                    <p>Help us understand how visitors interact with our platform by collecting anonymous information about page visits and user behavior.</p>
                    <span class="cookie-tag tag-analytics">Optional</span>
                </div>

                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-ad"></i>
                    </div>
                    <h3>Marketing Cookies</h3>
                    <p>Used to deliver relevant advertisements and track marketing campaign effectiveness. We don't use these for targeted ads without consent.</p>
                    <span class="cookie-tag tag-marketing">Optional</span>
                </div>

                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-user-md"></i>
                    </div>
                    <h3>Session Cookies</h3>
                    <p>Temporary cookies that expire when you close your browser. They maintain your login state during your visit for security.</p>
                    <span class="cookie-tag tag-essential">Session Only</span>
                </div>

                <div class="cookie-card">
                    <div class="cookie-icon">
                        <i class="fas fa-calendar-alt"></i>
                    </div>
                    <h3>Preference Cookies</h3>
                    <p>Remember your settings between visits, such as dashboard layout, theme preference, and notification settings.</p>
                    <span class="cookie-tag tag-functional">1 Year</span>
                </div>
            </div>

            <!-- Detailed Cookie Table -->
            <h2>Cookie Details</h2>
            <div class="cookie-table-container">
                <table class="cookie-table">
                    <thead>
                        <tr>
                            <th>Cookie Name</th>
                            <th>Type</th>
                            <th>Purpose</th>
                            <th>Duration</th>
                            <th>Provider</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><code>session_id</code></td>
                            <td><span class="badge" style="background: var(--success-light); color: var(--success);">Essential</span></td>
                            <td>Maintains your login session</td>
                            <td><span class="badge badge-days">Session</span></td>
                            <td>CareSuite</td>
                        </tr>
                        <tr>
                            <td><code>csrf_token</code></td>
                            <td><span class="badge" style="background: var(--success-light); color: var(--success);">Essential</span></td>
                            <td>Security - prevents cross-site request forgery</td>
                            <td><span class="badge badge-days">Session</span></td>
                            <td>CareSuite</td>
                        </tr>
                        <tr>
                            <td><code>user_preferences</code></td>
                            <td><span class="badge" style="background: var(--secondary-light); color: var(--secondary);">Functional</span></td>
                            <td>Stores your dashboard layout and theme</td>
                            <td><span class="badge badge-days">365 days</span></td>
                            <td>CareSuite</td>
                        </tr>
                        <tr>
                            <td><code>analytics_id</code></td>
                            <td><span class="badge" style="background: var(--accent-light); color: var(--accent);">Analytics</span></td>
                            <td>Anonymous user tracking for analytics</td>
                            <td><span class="badge badge-days">730 days</span></td>
                            <td>Google Analytics</td>
                        </tr>
                        <tr>
                            <td><code>session_metrics</code></td>
                            <td><span class="badge" style="background: var(--accent-light); color: var(--accent);">Analytics</span></td>
                            <td>Tracks page views and feature usage</td>
                            <td><span class="badge badge-days">30 days</span></td>
                            <td>CareSuite</td>
                        </tr>
                        <tr>
                            <td><code>notification_settings</code></td>
                            <td><span class="badge" style="background: var(--secondary-light); color: var(--secondary);">Functional</span></td>
                            <td>Remembers your notification preferences</td>
                            <td><span class="badge badge-days">180 days</span></td>
                            <td>CareSuite</td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Consent Controls -->
            <h2>Manage Your Consent</h2>
            <div class="consent-section">
                <div class="consent-title">
                    <i class="fas fa-sliders-h"></i>
                    <h3 style="margin: 0;">Cookie Preferences</h3>
                </div>
                
                <div class="consent-grid">
                    <div class="consent-item">
                        <div class="consent-info">
                            <h4>Essential Cookies</h4>
                            <p>Required for platform functionality</p>
                        </div>
                        <div class="toggle-switch disabled active"></div>
                    </div>

                    <div class="consent-item">
                        <div class="consent-info">
                            <h4>Functional Cookies</h4>
                            <p>Remember your preferences</p>
                        </div>
                        <div class="toggle-switch active" onclick="toggleConsent(this)"></div>
                    </div>

                    <div class="consent-item">
                        <div class="consent-info">
                            <h4>Analytics Cookies</h4>
                            <p>Help us improve our platform</p>
                        </div>
                        <div class="toggle-switch" onclick="toggleConsent(this)"></div>
                    </div>

                    <div class="consent-item">
                        <div class="consent-info">
                            <h4>Marketing Cookies</h4>
                            <p>Personalized advertisements</p>
                        </div>
                        <div class="toggle-switch" onclick="toggleConsent(this)"></div>
                    </div>
                </div>

                <div style="margin-top: 30px; display: flex; gap: 15px; justify-content: flex-end;">
                    <button class="settings-btn settings-btn-secondary" onclick="saveConsent('reject')">Reject All Optional</button>
                    <button class="settings-btn settings-btn-primary" onclick="saveConsent('accept')">Save Preferences</button>
                    <button class="settings-btn settings-btn-primary" onclick="acceptAll()">Accept All</button>
                </div>
            </div>

            <!-- Cookie Banner Preview -->
            <h2>How Our Cookie Banner Looks</h2>
            <div class="banner-preview">
                <h3>Live Preview</h3>
                <p>This is how our cookie consent banner appears when you first visit CareSuite:</p>
                
                <div class="preview-banner">
                    <p>
                        <i class="fas fa-cookie-bite" style="color: var(--primary); font-size: 1.5rem;"></i>
                        We use cookies to enhance your experience. By continuing, you agree to our cookie policy.
                    </p>
                    <div class="btn-group">
                        <button class="preview-btn preview-btn-secondary" onclick="showNotification('Customize settings panel opened')">Customize</button>
                        <button class="preview-btn preview-btn-primary" onclick="acceptAll()">Accept All</button>
                    </div>
                </div>
            </div>

            <!-- FAQ Section -->
            <h2>Frequently Asked Questions</h2>
            <div class="faq-section">
                <div class="faq-grid">
                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>Can I use CareSuite without cookies?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            Essential cookies are required for basic functionality like login and security. You cannot use our platform without accepting essential cookies. Optional cookies can be disabled.
                        </div>
                    </div>

                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>How do I delete cookies?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            You can delete cookies through your browser settings. Each browser has different instructions - check your browser's help section for specific steps.
                        </div>
                    </div>

                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>Do you share cookie data?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            We do not sell cookie data. Analytics data is shared with Google Analytics in anonymized form. We never share personally identifiable information.
                        </div>
                    </div>

                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>How often do cookies expire?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            Session cookies expire when you close your browser. Persistent cookies have varying durations from 30 days to 2 years, depending on their purpose.
                        </div>
                    </div>

                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>Are cookies secure in healthcare?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            Yes. We use encrypted cookies for all sensitive data. Our platform is HIPAA-compliant and follows strict security standards for cookie handling.
                        </div>
                    </div>

                    <div class="faq-item" onclick="toggleFaq(this)">
                        <div class="faq-question">
                            <h4><i class="fas fa-question-circle" style="color: var(--primary); margin-right: 10px;"></i>Can I change my mind later?</h4>
                            <i class="fas fa-chevron-down"></i>
                        </div>
                        <div class="faq-answer">
                            Absolutely! You can update your cookie preferences anytime through the "Cookie Settings" link in our footer or your account settings.
                        </div>
                    </div>
                </div>
            </div>

            <!-- Settings Panel -->
            <div class="settings-panel">
                <div class="settings-header">
                    <h3 style="margin: 0;"><i class="fas fa-cog" style="margin-right: 10px; color: var(--primary);"></i>Advanced Cookie Settings</h3>
                    <div class="settings-actions">
                        <button class="settings-btn settings-btn-secondary" onclick="resetToDefault()">Reset to Default</button>
                        <button class="settings-btn settings-btn-primary" onclick="saveSettings()">Save Settings</button>
                    </div>
                </div>

                <div style="margin-top: 20px;">
                    <div class="consent-item" style="margin-bottom: 15px;">
                        <div class="consent-info">
                            <h4>Third-Party Cookies</h4>
                            <p>Allow cookies from trusted partners for enhanced features</p>
                        </div>
                        <div class="toggle-switch" onclick="toggleConsent(this)"></div>
                    </div>

                    <div class="consent-item" style="margin-bottom: 15px;">
                        <div class="consent-info">
                            <h4>Cross-Site Tracking</h4>
                            <p>Allow tracking across different websites (for research)</p>
                        </div>
                        <div class="toggle-switch" onclick="toggleConsent(this)"></div>
                    </div>

                    <div class="consent-item">
                        <div class="consent-info">
                            <h4>Performance Cookies</h4>
                            <p>Help us measure and improve platform performance</p>
                        </div>
                        <div class="toggle-switch active" onclick="toggleConsent(this)"></div>
                    </div>
                </div>
            </div>

            <!-- Third-Party Cookies -->
            <h2>Third-Party Cookies</h2>
            <p>We use the following third-party services that may place cookies on your device:</p>
            
            <div class="cookie-table-container">
                <table class="cookie-table">
                    <thead>
                        <tr>
                            <th>Provider</th>
                            <th>Purpose</th>
                            <th>Privacy Policy</th>
                            <th>Opt-Out</th>
                        </tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>Google Analytics</td>
                            <td>Anonymous usage analytics</td>
                            <td><a href="#" style="color: var(--primary);">View Policy</a></td>
                            <td><button class="preview-btn preview-btn-secondary" style="padding: 4px 12px;">Opt Out</button></td>
                        </tr>
                        <tr>
                            <td>Intercom</td>
                            <td>Customer support chat</td>
                            <td><a href="#" style="color: var(--primary);">View Policy</a></td>
                            <td><button class="preview-btn preview-btn-secondary" style="padding: 4px 12px;">Opt Out</button></td>
                        </tr>
                        <tr>
                            <td>Mixpanel</td>
                            <td>Product analytics</td>
                            <td><a href="#" style="color: var(--primary);">View Policy</a></td>
                            <td><button class="preview-btn preview-btn-secondary" style="padding: 4px 12px;">Opt Out</button></td>
                        </tr>
                    </tbody>
                </table>
            </div>

            <!-- Browser Instructions -->
            <h2>How to Control Cookies in Your Browser</h2>
            <div class="cookie-types" style="grid-template-columns: repeat(4, 1fr);">
                <div class="cookie-card" style="padding: 20px;">
                    <div class="cookie-icon" style="width: 50px; height: 50px; font-size: 1.5rem;">
                        <i class="fab fa-chrome"></i>
                    </div>
                    <h3 style="font-size: 1.1rem;">Chrome</h3>
                    <p style="font-size: 0.9rem;">Settings → Privacy → Cookies</p>
                </div>

                <div class="cookie-card" style="padding: 20px;">
                    <div class="cookie-icon" style="width: 50px; height: 50px; font-size: 1.5rem;">
                        <i class="fab fa-firefox"></i>
                    </div>
                    <h3 style="font-size: 1.1rem;">Firefox</h3>
                    <p style="font-size: 0.9rem;">Options → Privacy → Cookies</p>
                </div>

                <div class="cookie-card" style="padding: 20px;">
                    <div class="cookie-icon" style="width: 50px; height: 50px; font-size: 1.5rem;">
                        <i class="fab fa-safari"></i>
                    </div>
                    <h3 style="font-size: 1.1rem;">Safari</h3>
                    <p style="font-size: 0.9rem;">Preferences → Privacy → Cookies</p>
                </div>

                <div class="cookie-card" style="padding: 20px;">
                    <div class="cookie-icon" style="width: 50px; height: 50px; font-size: 1.5rem;">
                        <i class="fab fa-edge"></i>
                    </div>
                    <h3 style="font-size: 1.1rem;">Edge</h3>
                    <p style="font-size: 0.9rem;">Settings → Cookies</p>
                </div>
            </div>

            <!-- Last Updated -->
            <div style="text-align: center; margin-top: 60px; padding: 20px; border-top: 1px solid var(--border-color);">
                <p class="text-muted">
                    <i class="fas fa-calendar-alt me-2"></i>
                    Last Updated: March 1, 2026 | Version 2.1
                </p>
                <p class="text-muted" style="font-size: 0.9rem;">
                    By continuing to use CareSuite, you consent to our use of cookies as described in this policy.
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
                    <li><a href="cookie-policy.jsp">Cookie Policy</a></li>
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

        // Toggle Consent Switch
        function toggleConsent(element) {
            if (!element.classList.contains('disabled')) {
                element.classList.toggle('active');
                showNotification('Preference updated');
            }
        }

        // Toggle FAQ
        function toggleFaq(element) {
            element.classList.toggle('active');
        }

        // Accept All
        function acceptAll() {
            document.querySelectorAll('.toggle-switch:not(.disabled)').forEach(switch_ => {
                switch_.classList.add('active');
            });
            showNotification('All cookies accepted');
        }

        // Save Consent
        function saveConsent(type) {
            if (type === 'reject') {
                document.querySelectorAll('.toggle-switch:not(.disabled)').forEach(switch_ => {
                    switch_.classList.remove('active');
                });
                showNotification('All optional cookies rejected');
            } else {
                showNotification('Preferences saved');
            }
        }

        // Save Settings
        function saveSettings() {
            showNotification('Advanced settings saved');
        }

        // Reset to Default
        function resetToDefault() {
            document.querySelectorAll('.toggle-switch:not(.disabled)').forEach((switch_, index) => {
                if (index < 2) {
                    switch_.classList.add('active');
                } else {
                    switch_.classList.remove('active');
                }
            });
            showNotification('Reset to default settings');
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