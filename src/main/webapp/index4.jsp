<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>CareSuite - Healthcare Connected</title>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- Custom CSS -->
    <style>
        /* CSS Variables for Theme */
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

        .display-font {
            font-family: 'Poppins', sans-serif;
        }

        h1, h2, h3, h4, h5, h6 {
            font-family: 'Poppins', sans-serif;
            font-weight: 700;
        }

        a {
            text-decoration: none;
            color: inherit;
            transition: color var(--transition-speed) ease;
        }

        ul {
            list-style: none;
        }

        img {
            max-width: 100%;
            height: auto;
            display: block;
        }

        .container {
            width: 100%;
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1rem;
        }

        @media (min-width: 640px) {
            .container {
                padding: 0 1.5rem;
            }
        }

        @media (min-width: 1024px) {
            .container {
                padding: 0 2rem;
            }
        }

        /* Modern Header CSS */
        .modern-header {
            position: sticky;
            top: 0;
            z-index: 1000;
            background:#f4f7fa;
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
        .logo-section {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 8px;
            text-decoration: none;
            transition: transform 0.3s ease;
        }

        .logo:hover {
            transform: translateY(-1px);
        }

        .logo-icon {
            font-size: 1.75rem;
            color: var(--primary);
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

        .logo-img {
            height: 60px;
            width: auto;
            object-fit: contain;
        }

        /* --- Hero Section with Enhanced Animations --- */
        .hero-section {
            position: relative;
            padding-top: 60px;
            padding-bottom: 0;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            overflow: hidden;
        }

        .hero-title {
            font-size: 3.5rem;
            font-weight: 800;
            text-align: center;
            line-height: 1.15;
            margin-bottom: 2rem;
            color: #000;
            animation: titleGlow 3s ease-in-out infinite;
        }

        .hero-title span {
            color: #3bb300;
            position: relative;
            display: inline-block;
        }

        .hero-title span::after {
            content: '';
            position: absolute;
            bottom: -5px;
            left: 0;
            width: 100%;
            height: 3px;
            background: linear-gradient(90deg, transparent, #3bb300, transparent);
            animation: underlinePulse 2s ease-in-out infinite;
        }

        /* Enhanced Circular Background Animation */
        .hero-bg-circles {
            position: absolute;
            top: 55%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 100%;
            height: 100%;
            z-index: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            pointer-events: none;
        }

        .ripple {
            position: absolute;
            border-radius: 50%;
            border: 2px solid rgba(59, 179, 0, 0.15);
            background: rgba(59, 179, 0, 0.03);
            animation: enhanced-ripple-pulse 4s infinite ease-in-out;
        }

        .r1 {
            width: 600px;
            height: 600px;
            border-width: 3px;
            border-color: rgba(59, 179, 0, 0.2);
            box-shadow: 0 0 50px rgba(59, 179, 0, 0.1);
        }

        .r2 {
            width: 800px;
            height: 800px;
            animation-delay: 1s;
            opacity: 0.7;
            border-width: 2px;
            border-color: rgba(59, 179, 0, 0.15);
            box-shadow: 0 0 70px rgba(59, 179, 0, 0.08);
        }

        .r3 {
            width: 1000px;
            height: 1000px;
            animation-delay: 2s;
            opacity: 0.5;
            border-color: rgba(59, 179, 0, 0.1);
            border-width: 1px;
            box-shadow: 0 0 90px rgba(59, 179, 0, 0.05);
        }

        @keyframes enhanced-ripple-pulse {
            0% {
                transform: scale(0.95);
                opacity: 0.3;
                border-color: rgba(59, 179, 0, 0.3);
            }
            50% {
                transform: scale(1.05);
                opacity: 0.8;
                border-color: rgba(59, 179, 0, 0.6);
                box-shadow: 0 0 80px rgba(59, 179, 0, 0.4);
            }
            100% {
                transform: scale(0.95);
                opacity: 0.3;
                border-color: rgba(59, 179, 0, 0.3);
            }
        }

        @keyframes titleGlow {
            0%, 100% {
                text-shadow: 0 0 20px rgba(59, 179, 0, 0.1);
            }
            50% {
                text-shadow: 0 0 40px rgba(59, 179, 0, 0.3);
            }
        }

        @keyframes underlinePulse {
            0%, 100% {
                opacity: 0.3;
                transform: scaleX(0.8);
            }
            50% {
                opacity: 1;
                transform: scaleX(1.2);
            }
        }

        /* Enhanced Heartbeat Line Animation */
        .heartbeat-wrapper {
            position: absolute;
            top: 50%;
            left: 0;
            width: 100%;
            height: 200px;
            z-index: 1;
            transform: translateY(-50%);
            pointer-events: none;
            opacity: 0.8;
        }

        .heartbeat-path {
            fill: none;
            stroke: #3bb300;
            stroke-width: 4;
            stroke-dasharray: 2000;
            stroke-dashoffset: 2000;
            filter: drop-shadow(0 0 10px #3bb300);
            animation: enhancedHeartbeat 4s linear infinite;
        }

        .heartbeat-glow {
            fill: none;
            stroke: rgba(59, 179, 0, 0.3);
            stroke-width: 8;
            filter: blur(5px);
            animation: heartbeatGlow 4s linear infinite;
        }

        @keyframes enhancedHeartbeat {
            0% {
                stroke-dashoffset: 2000;
                opacity: 0;
                stroke-width: 4;
            }
            10% {
                opacity: 1;
                stroke-width: 6;
            }
            30% {
                stroke-width: 4;
            }
            50% {
                stroke-dashoffset: 0;
                opacity: 1;
                stroke-width: 4;
            }
            60% {
                opacity: 0.8;
            }
            70% {
                opacity: 0;
                stroke-dashoffset: -2000;
            }
            100% {
                stroke-dashoffset: -2000;
                opacity: 0;
            }
        }

        @keyframes heartbeatGlow {
            0%, 100% {
                opacity: 0.1;
                stroke-width: 8;
            }
            50% {
                opacity: 0.5;
                stroke-width: 12;
            }
        }

        /* Multiple heartbeat lines for depth */
        .heartbeat-line {
            position: absolute;
            width: 100%;
            height: 100%;
            top: 0;
            left: 0;
        }

        .heartbeat-line:nth-child(2) {
            transform: translateY(-20px);
            opacity: 0.3;
            filter: blur(3px);
        }

        .heartbeat-line:nth-child(3) {
            transform: translateY(20px);
            opacity: 0.3;
            filter: blur(3px);
        }

        /* Main Doctor Image */
        .hero-image-container {
            position: relative;
            z-index: 2;
            margin-top: 20px;
            display: flex;
            justify-content: center;
            width: 100%;
            max-width: 1200px;
        }

        .doctor-group-img {
            max-width: 85%;
            height: auto;
            mask-image: linear-gradient(black 85%, transparent 100%);
            -webkit-mask-image: linear-gradient(black 85%, transparent 100%);
            animation: imageFloat 6s ease-in-out infinite;
        }

        @keyframes imageFloat {
            0%, 100% {
                transform: translateY(0) scale(1);
            }
            50% {
                transform: translateY(-15px) scale(1.02);
            }
        }

        /* Enhanced Floating Widgets */
        .floating-widget {
            position: absolute;
            background: white;
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.08);
            border-radius: 12px;
            z-index: 4;
            animation: enhancedFloat 5s ease-in-out infinite;
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255, 255, 255, 0.2);
        }

        @keyframes enhancedFloat {
            0% {
                transform: translateY(0px) rotate(0deg);
            }
            25% {
                transform: translateY(-15px) rotate(1deg);
            }
            50% {
                transform: translateY(-25px) rotate(0deg);
            }
            75% {
                transform: translateY(-15px) rotate(-1deg);
            }
            100% {
                transform: translateY(0px) rotate(0deg);
            }
        }

        /* Chart Widget */
        .widget-chart {
            top: 15%;
            left: -6%;
            padding: 15px;
            width: 220px;
            animation-delay: 0.5s;
        }

        .chart-bars {
            display: flex;
            align-items: flex-end;
            justify-content: space-between;
            height: 60px;
            margin-top: 10px;
        }

        .c-bar {
            width: 8px;
            background: #E5E7EB;
            border-radius: 4px;
            transition: height 0.3s ease;
            animation: barPulse 2s ease-in-out infinite;
        }

        .c-bar.active {
            background: linear-gradient(180deg, #3bb300 0%, #298500 100%);
            animation: activeBarPulse 1.5s ease-in-out infinite;
        }

        @keyframes barPulse {
            0%, 100% {
                opacity: 0.7;
            }
            50% {
                opacity: 1;
            }
        }

        @keyframes activeBarPulse {
            0%, 100% {
                transform: scaleY(1);
                filter: brightness(1);
            }
            50% {
                transform: scaleY(1.1);
                filter: brightness(1.2);
            }
        }

        /* Video Widget */
        .widget-video {
            top: 50%;
            right: 12%;
            padding: 12px 25px;
            border-radius: 50px;
            display: flex;
            gap: 25px;
            align-items: center;
            border: 1px solid #f3f3f3;
            animation-delay: 1s;
        }

        .video-btn {
            font-size: 1.2rem;
            color: #374151;
            cursor: pointer;
            transition: all 0.3s ease;
            animation: iconPulse 3s ease-in-out infinite;
        }

        .video-btn:nth-child(2) {
            animation-delay: 0.5s;
        }

        .video-btn:nth-child(3) {
            animation-delay: 1s;
        }

        .video-btn:hover {
            color: #3bb300;
            transform: scale(1.2);
        }

        .video-btn-end {
            color: #ef4444;
            transform: rotate(135deg);
            font-size: 1.4rem;
        }

        @keyframes iconPulse {
            0%, 100% {
                transform: scale(1);
            }
            50% {
                transform: scale(1.1);
            }
        }

        /* Enhanced Green Cross Icons */
        .icon-plus {
            position: absolute;
            color: #3bb300;
            background: white;
            border: 1px solid #3bb300;
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            box-shadow: 0 4px 10px rgba(59, 179, 0, 0.15);
            animation: enhancedSpinFloat 8s infinite linear;
        }

        @keyframes enhancedSpinFloat {
            0% {
                transform: translate(0, 0) rotate(0deg) scale(1);
            }
            25% {
                transform: translate(10px, -15px) rotate(90deg) scale(1.2);
            }
            50% {
                transform: translate(0, -20px) rotate(180deg) scale(1);
            }
            75% {
                transform: translate(-10px, -15px) rotate(270deg) scale(1.2);
            }
            100% {
                transform: translate(0, 0) rotate(360deg) scale(1);
            }
        }

        .plus-1 {
            top: 50%;
            left: 15%;
            animation-delay: 0.2s;
        }

        .plus-2 {
            bottom: 30%;
            right: 20%;
            animation-delay: 0.7s;
        }

        /* Bottom Angled Shape with Enhanced Animation */
        .bottom-shape {
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 150px;
            z-index: 3;
        }

        .shape-path {
            fill: #9bc588;
            opacity: 0.9;
            animation: shapePulse 4s ease-in-out infinite;
        }

        .shape-overlay {
            fill: #adcc9e;
            opacity: 0.4;
            animation: shapePulse 4s ease-in-out infinite reverse;
        }

        @keyframes shapePulse {
            0%, 100% {
                opacity: 0.9;
                transform: scaleY(1);
            }
            50% {
                opacity: 1;
                transform: scaleY(1.1);
            }
        }

        /* Dashboard Callout */
        .dashboard-callout {
            position: absolute;
            top: 20px;
            left: 50%;
            transform: translateX(-50%);
            z-index: 100;
            background: rgba(255, 255, 255, 0.95);
            border: 2px solid #8CB369;
            border-radius: 12px;
            padding: 12px 20px;
            box-shadow: 0 10px 30px rgba(140, 179, 105, 0.3);
            backdrop-filter: blur(10px);
            animation: enhancedPulseCallout 2.5s infinite;
        }

        @keyframes enhancedPulseCallout {
            0%, 100% {
                transform: translateX(-50%) translateY(0);
                box-shadow: 0 10px 30px rgba(140, 179, 105, 0.3);
            }
            25% {
                transform: translateX(-50%) translateY(-5px);
                box-shadow: 0 15px 40px rgba(140, 179, 105, 0.5);
            }
            50% {
                transform: translateX(-50%) translateY(-10px);
                box-shadow: 0 20px 50px rgba(140, 179, 105, 0.6);
            }
            75% {
                transform: translateX(-50%) translateY(-5px);
                box-shadow: 0 15px 40px rgba(140, 179, 105, 0.5);
            }
        }

        .callout-content {
            display: flex;
            align-items: center;
            gap: 8px;
            color: #8CB369;
            font-weight: 600;
            font-size: 0.95rem;
        }

        .callout-arrow {
            margin-left: 8px;
            animation: enhancedBounce 1.5s infinite;
        }

        @keyframes enhancedBounce {
            0%, 100% {
                transform: translateY(0);
            }
            50% {
                transform: translateY(10px);
            }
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
            0%, 100% {
                box-shadow: 0 0 20px rgba(140, 179, 105, 0.5);
            }
            50% {
                box-shadow: 0 0 40px rgba(140, 179, 105, 0.8);
            }
        }

         .transition-colors {
            transition: color var(--transition-speed) ease, background-color var(--transition-speed) ease, border-color var(--transition-speed) ease;
        }

        .transition-transform {
            transition: transform var(--transition-speed) ease;
        }

        .transition-shadow {
            transition: box-shadow var(--transition-speed) ease;
        }

        /* Navigation Styles */
        nav {
            position: sticky;
            top: 0;
            z-index: 50;
            background-color: rgba(var(--background-color), 0.95);
            backdrop-filter: blur(4px);
            border-bottom: 1px solid var(--border-color);
            height: 80px;
            display: flex;
            align-items: center;
        }

        .nav-container {
            width: 100%;
            max-width: 1280px;
            margin: 0 auto;
            padding: 0 1rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .logo {
            display: flex;
            align-items: center;
            gap: 0.5rem;
            font-family: 'Poppins', sans-serif;
            font-weight: 700;
            font-size: 1.5rem;
            color: var(--text-color);
        }

        .logo-icon {
            color: var(--primary);
            font-size: 2.5rem;
        }

        .nav-links {
            display: none;
            align-items: center;
            gap: 2rem;
        }

        @media (min-width: 768px) {
            .nav-links {
                display: flex;
            }
        }

        .nav-link {
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--text-gray-color);
        }

        .nav-link:hover {
            color: var(--primary);
        }

        .btn-signup {
            background-color: var(--white);
            color: var(--primary);
            border: 1px solid var(--border-color);
            padding: 0.5rem 1.25rem;
            border-radius: 9999px;
            font-size: 0.875rem;
            font-weight: 600;
            box-shadow: 0 1px 2px var(--shadow-color);
            transition: all var(--transition-speed) ease;
        }

        .btn-signup:hover {
            box-shadow: 0 4px 6px var(--shadow-color);
            transform: translateY(-2px);
        }

        /* Hero Section */
        .hero {
            position: relative;
            padding-top: 5rem;
            padding-bottom: 0;
            overflow: hidden;
        }

        .hero-title {
            font-size: 2.25rem;
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 1.5rem;
            line-height: 1.25;
            animation: fadeInUp 1s ease-out;
        }

        @media (min-width: 768px) {
            .hero-title {
                font-size: 3.75rem;
            }
        }

        .hero-subtitle {
            font-size: 1.125rem;
            color: var(--text-gray-color);
            max-width: 768px;
            margin: 0 auto 2.5rem;
            animation: fadeInUp 1s ease-out 0.2s both;
        }

        @media (min-width: 768px) {
            .hero-subtitle {
                font-size: 1.25rem;
            }
        }

        .hero-buttons {
            display: flex;
            flex-direction: column;
            gap: 1rem;
            justify-content: center;
            margin-bottom: 4rem;
            animation: fadeInUp 1s ease-out 0.4s both;
        }

        @media (min-width: 640px) {
            .hero-buttons {
                flex-direction: row;
            }
        }

        .btn-primary {
            background-color: var(--primary);
            color: white;
            padding: 0.75rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
            box-shadow: 0 10px 15px -3px rgba(140, 179, 105, 0.3);
            transition: all var(--transition-speed) ease;
        }

        .btn-primary:hover {
            background-color: var(--primary-hover);
            transform: translateY(-3px);
            box-shadow: 0 20px 25px -5px rgba(140, 179, 105, 0.4);
        }

        .btn-secondary {
            background-color: var(--white);
            color: var(--text-color);
            border: 1px solid var(--border-color);
            padding: 0.75rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
            transition: all var(--transition-speed) ease;
        }

        .btn-secondary:hover {
            background-color: var(--surface-color);
            transform: translateY(-3px);
            box-shadow: 0 10px 15px -3px var(--shadow-color);
        }

        .hero-image {
            position: relative;
            z-index: 10;
            max-width: 896px;
            margin: 0 auto;
            margin-bottom:-120px;
        }

        .hero-image img {
            width: 100%;
            height: auto;
            object-fit: cover;
            border-radius: 1.5rem 1.5rem 0 0;
            animation: fadeIn 1s ease-out 0.6s both;
        }

        .diagonal-band {
            position: absolute;
            bottom: 0;
            left: 0;
            width: 100%;
            height: 160px;
            background-color: var(--primary);
            transform: skewY(6deg);
            transform-origin: bottom left;
            z-index: 30;
            animation: slideInFromLeft 1s ease-out;
        }

        /* Trusted By Section */
        .trusted-section {
            background-color: var(--surface-color);
            border-bottom: 1px solid var(--border-color);
            padding: 3rem 0;
        }

        .trusted-title {
            font-size: 0.75rem;
            font-weight: 700;
            color: var(--text-gray-color);
            text-transform: uppercase;
            letter-spacing: 0.1em;
            margin-bottom: 0.5rem;
        }

        .trusted-subtitle {
            font-size: 0.875rem;
            color: var(--text-gray-color);
            margin-bottom: 2rem;
        }

        .trusted-logos {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            align-items: center;
            gap: 2rem;
            opacity: 0.6;
            filter: grayscale(100%);
            transition: all var(--transition-speed) ease;
        }

        .trusted-logos:hover {
            filter: grayscale(0%);
        }

        @media (min-width: 768px) {
            .trusted-logos {
                gap: 4rem;
            }
        }

        /* Roles Section */
        .roles-section {
            background-color: var(--background-color);
            padding: 5rem 0;
        }

        .section-title {
            font-size: 1.875rem;
            font-weight: 700;
            color: var(--text-color);
            text-align: center;
            margin-bottom: 4rem;
        }

        .roles-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 2rem;
        }

        @media (min-width: 768px) {
            .roles-grid {
                grid-template-columns: repeat(3, 1fr);
            }
        }

        .role-card {
            background-color: var(--white);
            border-radius: 1.25rem;
            border: 1px solid var(--border-color);
            overflow: hidden;
            box-shadow: 0 10px 15px -3px var(--shadow-color);
            transition: all var(--transition-speed) ease;
        }

        .role-card:hover {
            box-shadow: 0 20px 25px -5px var(--shadow-color);
            transform: translateY(-5px);
        }

        .role-card-image {
            height: 12rem;
            overflow: hidden;
        }

        .role-card-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.5s ease;
        }

        .role-card:hover .role-card-image img {
            transform: scale(1.05);
        }

        .role-card-content {
            padding: 1.5rem;
        }

        .role-card-title {
            font-size: 1.125rem;
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 0.5rem;
        }

        .role-card-description {
            font-size: 0.875rem;
            color: var(--text-gray-color);
            margin-bottom: 1rem;
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .role-card-link {
            color: var(--primary);
            font-size: 0.75rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.025em;
        }

        .role-card-link:hover {
            text-decoration: underline;
        }

        /* Specialties Section */
        .specialties-section {
            background-color: var(--surface-color);
            padding: 5rem 0;
        }

        .specialties-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 3rem;
            align-items: center;
        }

        @media (min-width: 1024px) {
            .specialties-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        .specialty-grid-inner {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 1rem;
        }

        .specialty-card {
            border: 1px solid var(--border-color);
            border-radius: 0.75rem;
            background-color: var(--white);
            padding: 1rem;
        }

        .specialty-icon {
            color: var(--primary);
            font-size: 1.875rem;
            margin-bottom: 0.5rem;
        }

        .specialty-card-title {
            font-size: 1rem;
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 0.25rem;
        }

        .specialty-card-description {
            font-size: 0.75rem;
            color: var(--text-gray-color);
        }

        /* Appointments Section */
        .appointments-section {
            background-color: var(--background-color);
            padding: 5rem 0;
        }

        .appointments-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 4rem;
            align-items: center;
        }

        @media (min-width: 1024px) {
            .appointments-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        .appointments-image-container {
            position: relative;
        }

        .appointments-image-bg {
            position: absolute;
            inset: 0;
            background-color: rgba(140, 179, 105, 0.1);
            border-radius: 1.5rem;
            filter: blur(32px);
            transform: rotate(-3deg);
        }

        .appointments-image {
            position: relative;
            border-radius: 1rem;
            border: 1px solid var(--border-color);
            box-shadow: 0 25px 50px -12px var(--shadow-color);
            z-index: 10;
            width: 100%;
            animation: float 4s ease-in-out infinite;
        }

        .feature-list {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
            margin-bottom: 2rem;
        }

        .feature-item {
            display: flex;
            align-items: center;
            color: var(--text-color);
        }

        .feature-icon {
            color: var(--primary);
            margin-right: 0.75rem;
        }

        /* Workflow Section */
        .workflow-section {
            background-color: var(--surface-color);
            padding: 5rem 0;
            overflow: hidden;
        }

        .workflow-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 4rem;
            align-items: center;
        }

        @media (min-width: 1024px) {
            .workflow-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        .workflow-image-container {
            position: relative;
        }

        .workflow-image-bg {
            position: absolute;
            inset: 0;
            background: linear-gradient(135deg, rgba(140, 179, 105, 0.2), transparent);
            border-radius: 9999px;
            filter: blur(48px);
            transform: scale(0.9);
        }

        .workflow-image {
            position: relative;
            border-radius: 1.5rem;
            box-shadow: 0 25px 50px -12px var(--shadow-color);
            z-index: 10;
            width: 100%;
            height: 20rem;
            object-fit: cover;
            animation: fadeInRight 1s ease-out;
        }

        @media (min-width: 1024px) {
            .workflow-image {
                height: 24rem;
            }
        }

        .workflow-list {
            display: flex;
            flex-direction: column;
            gap: 1rem;
        }

        .workflow-item {
            display: flex;
            align-items: flex-start;
        }

        .workflow-icon {
            color: var(--primary);
            margin-right: 0.75rem;
            margin-top: 0.25rem;
        }

        /* Prescription Section */
        .prescription-section {
            background-color: var(--background-color);
            padding: 5rem 0;
        }

        .prescription-grid {
            display: grid;
            grid-template-columns: 1fr;
            gap: 4rem;
            align-items: center;
        }

        @media (min-width: 1024px) {
            .prescription-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        .prescription-image {
            width: 100%;
            height: 20rem;
            object-fit: cover;
            border-radius: 1.5rem;
            box-shadow: 0 25px 50px -12px var(--shadow-color);
            animation: fadeInLeft 1s ease-out;
        }

        @media (min-width: 1024px) {
            .prescription-image {
                height: 24rem;
            }
        }

        /* CTA Section */
        .cta-section {
            position: relative;
            background-color: var(--white);
            margin-top: 5rem;
            height: 24rem;
            width: 100%;
            overflow: hidden;
        }

        .cta-bg {
            position: absolute;
            inset: 0;
            background-color: #8cb369;
            opacity: 0.8;
            
            background-size: 20px 20px;
        }

        .cta-image-container {
            position: absolute;
            bottom: 0;
            right: 0;
            width: 100%;
            height: 100%;
            z-index: 10;
        }

        @media (min-width: 768px) {
            .cta-image-container {
                width: 50%;
            }
        }

        .cta-image {
            
            height: 100%;
            object-fit: cover;
            object-position: center;
            mask-image: linear-gradient(to left, rgba(0,0,0,1) 70%, rgba(0,0,0,0));
            margin-left: 320px;
            
        }

        .cta-form-container {
            position: absolute;
            bottom: 2.5rem;
            left: 1rem;
            z-index: 20;
            width: 100%;
            max-width: 600px;
        }

        @media (min-width: 768px) {
            .cta-form-container {
                left: 5rem;
            }
        }

        .cta-form {
            background-color: var(--white);
            padding: 1.5rem;
            border-radius: 0.75rem;
            box-shadow: 0 20px 25px -5px var(--shadow-color);
            border: 1px solid var(--border-color);
        }

        .cta-form-title {
            font-size: 1.125rem;
            font-weight: 700;
            color: var(--text-color);
            margin-bottom: 1rem;
        }

        .cta-form-fields {
            display: flex;
            flex-direction: column;
            gap: 0.75rem;
        }

        @media (min-width: 768px) {
            .cta-form-fields {
                flex-direction: row;
            }
        }

        .cta-input {
            flex: 1;
            border-radius: 0.375rem;
            border: 1px solid var(--border-color);
            background-color: #F9FAFB;
            color: var(--text-color);
            font-size: 0.875rem;
            padding: 0.5rem 0.75rem;
            transition: all var(--transition-speed) ease;
        }

        .cta-input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(140, 179, 105, 0.3);
        }

        .cta-button {
            background-color: var(--primary);
            color: white;
            font-size: 0.875rem;
            font-weight: 600;
            padding: 0.5rem 1.5rem;
            border-radius: 0.375rem;
            border: none;
            cursor: pointer;
            transition: background-color var(--transition-speed) ease;
        }

        .cta-button:hover {
            background-color: var(--primary-hover);
        }

        /* Footer */
        footer {
            background-color: #1F2937;
            color: #9CA3AF;
            padding: 3rem 0;
        }

        .footer-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 2rem;
        }

        @media (min-width: 768px) {
            .footer-grid {
                grid-template-columns: repeat(5, 1fr);
            }
        }

        .footer-col-2 {
            grid-column: span 2;
        }

        @media (min-width: 768px) {
            .footer-col-2 {
                grid-column: span 1;
            }
        }

        .footer-title {
            color: white;
            font-size: 1.25rem;
            font-weight: 700;
            margin-bottom: 1rem;
        }

        .footer-subtitle {
            font-size: 0.75rem;
            line-height: 1.5;
            margin-bottom: 1rem;
        }

        .footer-col-title {
            color: white;
            font-size: 0.875rem;
            font-weight: 600;
            margin-bottom: 1rem;
        }

        .footer-links {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .footer-link {
            font-size: 0.75rem;
            color: #9CA3AF;
            transition: color var(--transition-speed) ease;
        }

        .footer-link:hover {
            color: white;
        }

        .footer-divider {
            border-top: 1px solid #374151;
            margin-top: 3rem;
            padding-top: 2rem;
            text-align: center;
            font-size: 0.75rem;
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
            animation: pulse-glow 2s infinite;
        }

        .dark-mode-toggle:hover {
            transform: scale(1.1);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.3);
        }
        .logo-img {
		    height: 60px;
		    width: auto;
		    object-fit: contain;
		}
        

        /* Mobile Menu */
        .mobile-menu-button {
            display: block;
            background: none;
            border: none;
            color: var(--text-color);
            font-size: 1.5rem;
            cursor: pointer;
        }

        @media (min-width: 768px) {
            .mobile-menu-button {
                display: none;
            }
        }

        .mobile-menu {
            position: fixed;
            top: 80px;
            left: 0;
            width: 100%;
            background-color: var(--background-color);
            border-bottom: 1px solid var(--border-color);
            padding: 1rem;
            display: flex;
            flex-direction: column;
            gap: 1rem;
            transform: translateY(-100%);
            opacity: 0;
            transition: transform 0.3s ease, opacity 0.3s ease;
            z-index: 40;
        }

        .mobile-menu.active {
            transform: translateY(0);
            opacity: 1;
        }
        
    </style>
</head>
<body class="light-mode">
    <!-- Dark Mode Toggle -->
    <div class="dark-mode-toggle" id="darkModeToggle">
        <span class="material-icons-outlined" id="darkModeIcon">dark_mode</span>
    </div>

    <!-- Modern Header with Navigation -->
    <header class="modern-header">
        <!-- Main Navigation -->
        <nav class="compact-nav">
            <div class="container">
                <!-- Logo Section -->
                <div class="logo d-flex align-items-center">
                    <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png"
                         alt="CareSuite Logo"
                         class="logo-img">
                    <span class="logo-text ms-2">
                        <span class="logo-primary">Care</span><span class="logo-secondary">Suite</span>
                    </span>
                </div>
                
                <!-- Desktop Navigation -->
                <div class="desktop-nav">
                    <div class="nav-links">
                        <a href="#" class="nav-link active">
                            <span class="material-icons-outlined">home</span>
                            Home
                        </a>
                        <a href="features.jsp" class="nav-link">
                            <span class="material-icons-outlined">featured_play_list</span>
                            Features
                        </a>
                        <a href="plans.jsp" class="nav-link">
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

                <!-- Navigation Actions -->
                <div class="nav-actions">
                    <a href="login.jsp" class="btn-login">
                        <span class="material-icons-outlined">login</span>
                        Login
                    </a>
                    <a href="signup.jsp" class="btn-signup">
                        Get Started Free
                    </a>
                </div>

                <!-- Mobile Menu Button -->
                <button class="mobile-menu-btn" id="mobileMenuBtn">
                    <span class="material-icons-outlined">menu</span>
                </button>
            </div>
        </nav>

        <!-- Mobile Menu Overlay -->
        <div class="mobile-menu-overlay" id="mobileMenuOverlay">
            <div class="mobile-menu-content">
                <div class="mobile-menu-header">
                    <div class="logo d-flex align-items-center">
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png"
                             alt="CareSuite Logo"
                             class="logo-img">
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
                    <a href="#" class="mobile-nav-link active">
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

    <!-- Hero Section with Enhanced Animations -->
    <!-- Hero Section with Rotating Text Animation -->
<section class="hero-section">
    <!-- Background Elements with Enhanced Animation -->
    <div class="hero-bg-circles">
        <div class="ripple r1"></div>
        <div class="ripple r2"></div>
        <div class="ripple r3"></div>
    </div>

    <!-- Enhanced Heartbeat Animation with Multiple Lines -->
    <div class="heartbeat-wrapper">
        <!-- Main heartbeat line -->
        <svg class="heartbeat-line" viewBox="0 0 1200 200" preserveAspectRatio="none">
            <path class="heartbeat-glow"
                d="M0,100 L300,100 L330,30 L360,170 L390,100 L450,100 L480,30 L510,170 L540,100 L600,100 L630,30 L660,170 L690,100 L750,100 L780,30 L810,170 L840,100 L1200,100" />
            <path class="heartbeat-path"
                d="M0,100 L300,100 L330,30 L360,170 L390,100 L450,100 L480,30 L510,170 L540,100 L600,100 L630,30 L660,170 L690,100 L750,100 L780,30 L810,170 L840,100 L1200,100" />
        </svg>
        <!-- Secondary heartbeat line (offset) -->
        <svg class="heartbeat-line" viewBox="0 0 1200 200" preserveAspectRatio="none" style="opacity: 0.3; filter: blur(3px); transform: translateY(-20px);">
            <path class="heartbeat-path"
                d="M0,100 L300,100 L330,30 L360,170 L390,100 L450,100 L480,30 L510,170 L540,100 L600,100 L630,30 L660,170 L690,100 L750,100 L780,30 L810,170 L840,100 L1200,100" />
        </svg>
        <!-- Tertiary heartbeat line -->
        <svg class="heartbeat-line" viewBox="0 0 1200 200" preserveAspectRatio="none" style="opacity: 0.3; filter: blur(3px); transform: translateY(20px);">
            <path class="heartbeat-path"
                d="M0,100 L300,100 L330,30 L360,170 L390,100 L450,100 L480,30 L510,170 L540,100 L600,100 L630,30 L660,170 L690,100 L750,100 L780,30 L810,170 L840,100 L1200,100" />
        </svg>
    </div>

    <!-- Main Content with Rotating Text -->
    <div class="container text-center position-relative" style="z-index:5;">
        <div data-aos="fade-up" data-aos-duration="1000">
            <h1 class="hero-title">
                A Unified Operating Platform for
            </h1>
            <!-- Rotating Text Container -->
            <div class="rotating-text-container">
                <div class="rotating-text-wrapper" id="rotatingText">
                    <span class="rotating-text active" data-text="Modern Hospitals">Modern Hospitals</span>
                    <span class="rotating-text" data-text="Healthcare Professionals">Healthcare Professionals</span>
                    <span class="rotating-text" data-text="Patient Care">Patient Care</span>
                    <span class="rotating-text" data-text="Medical Excellence">Medical Excellence</span>
                    <span class="rotating-text" data-text="Digital Health">Digital Health</span>
                </div>
                <div class="rotating-indicator"></div>
            </div>
        </div>
    </div>

    <!-- Image & Floaters Container -->
    <div class="hero-image-container">
        <!-- Doctor Group Image -->
        <img src="uploads/doctos11.png"
            class="doctor-group-img" alt="Medical Team"
            onerror="this.src='https://placehold.co/1000x600/transparent/3bb300?text=Doctor+Group+Image'">

        <!-- Left: Chart Widget with Enhanced Animation -->
        <div class="floating-widget widget-chart">
            <div class="d-flex justify-content-between align-items-center mb-2">
                <div style="height:6px; width:40px; background:#e5e7eb; border-radius:3px;"></div>
                <div style="height:4px; width:10px; background:#e5e7eb; border-radius:2px;"></div>
            </div>
            <!-- Animated Bars -->
            <div class="chart-bars">
                <div class="c-bar" style="height: 40%"></div>
                <div class="c-bar" style="height: 60%"></div>
                <div class="c-bar active" style="height: 80%"></div>
                <div class="c-bar active" style="height: 100%"></div>
                <div class="c-bar" style="height: 50%"></div>
                <div class="c-bar" style="height: 70%"></div>
            </div>
            <i class="fa-solid fa-arrow-pointer"
                style="position:absolute; bottom:-10px; right:-10px; font-size:1.2rem; color:black; animation: iconPulse 2s infinite;"></i>
        </div>

        <!-- Right: Video Call Widget with Enhanced Animation -->
        <div class="floating-widget widget-video">
            <i class="fa-solid fa-video video-btn"></i>
            <i class="fa-solid fa-phone video-btn video-btn-end"></i>
            <i class="fa-solid fa-microphone video-btn"></i>
        </div>
    </div>

    <!-- Bottom Angled Shape Divider with Enhanced Animation -->
    <div class="bottom-shape">
        <svg viewBox="0 0 1440 320" preserveAspectRatio="none" style="width:100%; height:100%;">
            <path class="shape-overlay" d="M0,160 L1440,220 L1440,320 L0,320 Z"></path>
            <path class="shape-path" d="M0,190 L1440,320 L0,320 Z"></path>
        </svg>
    </div>
</section>

<style>
/* Rotating Text Styles */
.rotating-text-container {
    position: relative;
    height: 100px;
    margin: 0px auto;
    display: flex;
    justify-content: center;
    align-items: center;
}

.rotating-text-wrapper {
    position: relative;
    display: inline-block;
    min-width: 400px;
    text-align: center;
}

.rotating-text {
    position: absolute;
    left: 50%;
    transform: translateX(-50%);
    font-size: 3.5rem;
    font-weight: 800;
    color: #3bb300;
    opacity: 0;
    visibility: hidden;
    transition: all 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55);
    white-space: nowrap;
    text-shadow: 0 0 10px rgba(59, 179, 0, 0.3);
}

.rotating-text.active {
    opacity: 1;
    visibility: visible;
    transform: translateX(-50%) scale(1);
    animation: textGlow 2s ease-in-out infinite;
}

/* Animation for text change */
@keyframes textGlow {
    0%, 100% {
        text-shadow: 0 0 10px rgba(59, 179, 0, 0.3);
    }
    50% {
        text-shadow: 0 0 30px rgba(59, 179, 0, 0.7);
    }
}

/* Slide out animation */
.rotating-text.exit-left {
    animation: slideOutLeft 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55) forwards;
}

.rotating-text.exit-right {
    animation: slideOutRight 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55) forwards;
}

.rotating-text.enter-left {
    animation: slideInLeft 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55) forwards;
}

.rotating-text.enter-right {
    animation: slideInRight 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55) forwards;
}

@keyframes slideOutLeft {
    0% {
        opacity: 1;
        transform: translateX(-50%) scale(1);
    }
    100% {
        opacity: 0;
        transform: translateX(-150%) scale(0.8);
    }
}

@keyframes slideOutRight {
    0% {
        opacity: 1;
        transform: translateX(-50%) scale(1);
    }
    100% {
        opacity: 0;
        transform: translateX(50%) scale(0.8);
    }
}

@keyframes slideInLeft {
    0% {
        opacity: 0;
        transform: translateX(-150%) scale(0.8);
    }
    100% {
        opacity: 1;
        transform: translateX(-50%) scale(1);
    }
}

@keyframes slideInRight {
    0% {
        opacity: 0;
        transform: translateX(50%) scale(0.8);
    }
    100% {
        opacity: 1;
        transform: translateX(-50%) scale(1);
    }
}

/* Rotating indicator dot */
.rotating-indicator {
    position: absolute;
    bottom: -20px;
    left: 50%;
    transform: translateX(-50%);
    width: 50px;
    height: 4px;
    background: linear-gradient(90deg, transparent, #3bb300, transparent);
    animation: indicatorPulse 2s ease-in-out infinite;
}

@keyframes indicatorPulse {
    0%, 100% {
        width: 30px;
        opacity: 0.5;
    }
    50% {
        width: 80px;
        opacity: 1;
    }
}

/* Responsive adjustments */
@media (max-width: 768px) {
    .rotating-text {
        font-size: 2.5rem;
        white-space: normal;
        width: 100%;
        text-align: center;
    }
    
    .rotating-text-wrapper {
        min-width: 300px;
    }
}

@media (max-width: 480px) {
    .rotating-text {
        font-size: 1.8rem;
    }
    
    .rotating-text-wrapper {
        min-width: 250px;
    }
}
</style>

<script>
// Rotating Text Animation
document.addEventListener('DOMContentLoaded', function() {
    const rotatingTexts = document.querySelectorAll('.rotating-text');
    let currentIndex = 0;
    let isAnimating = false;
    
    // Function to change text with animation
    function changeText() {
        if (isAnimating) return;
        isAnimating = true;
        
        const currentText = rotatingTexts[currentIndex];
        const nextIndex = (currentIndex + 1) % rotatingTexts.length;
        const nextText = rotatingTexts[nextIndex];
        
        // Determine animation direction (alternate between left and right)
        const direction = currentIndex % 2 === 0 ? 'left' : 'right';
        
        // Remove active class from current text
        currentText.classList.remove('active');
        
        // Add exit animation
        if (direction === 'left') {
            currentText.classList.add('exit-left');
        } else {
            currentText.classList.add('exit-right');
        }
        
        // Prepare next text
        nextText.classList.remove('active', 'exit-left', 'exit-right', 'enter-left', 'enter-right');
        
        // Add enter animation to next text
        if (direction === 'left') {
            nextText.classList.add('enter-right');
        } else {
            nextText.classList.add('enter-left');
        }
        
        // After animation completes
        setTimeout(() => {
            // Clean up animations from current text
            currentText.classList.remove('exit-left', 'exit-right');
            
            // Clean up enter animations from next text
            nextText.classList.remove('enter-left', 'enter-right');
            
            // Activate next text
            nextText.classList.add('active');
            
            // Update index
            currentIndex = nextIndex;
            isAnimating = false;
        }, 800); // Match the animation duration
    }
    
    // Start the rotation
    setInterval(changeText, 3000); // Change every 3 seconds
    
    // Optional: Add hover pause functionality
    const container = document.querySelector('.rotating-text-container');
    let interval = setInterval(changeText, 3000);
    
    container.addEventListener('mouseenter', () => {
        clearInterval(interval);
    });
    
    container.addEventListener('mouseleave', () => {
        interval = setInterval(changeText, 3000);
    });
});
</script>

    <!-- Rest of your sections remain the same -->
    <section class="care-suite-hero">
    <!-- Dashboard Callout -->
    <div class="dashboard-callout animate-fade-in-up" style="animation-delay: 1.2s">
        <div class="callout-container">
            <div class="callout-content">
                <i class="fas fa-mouse-pointer"></i>
                <span>Explore the interactive dashboard Below</span>
                <div class="callout-arrow">
                    <i class="fas fa-arrow-down"></i>
                </div>
            </div>
            <button class="callout-close" id="calloutClose">
                <i class="fas fa-times"></i>
            </button>
        </div>
    </div>

    <div class="care-suite-container">
        <div class="care-suite-hero-content">
            <div class="care-suite-hero-text">
                <h1>CareSuite – A Connected Digital Healthcare Platform</h1>
                <p>Manage patients, labs, pharmacies, EMR, and care workflows in one unified system.</p>
                
                <div class="care-suite-hero-features">
                    <div class="care-suite-feature-item">
                        <i class="fas fa-shield-alt"></i>
                        <span>HIPAA Compliant</span>
                    </div>
                    <div class="care-suite-feature-item">
                        <i class="fas fa-sync-alt"></i>
                        <span>Real-time Updates</span>
                    </div>
                    <div class="care-suite-feature-item">
                        <i class="fas fa-mobile-alt"></i>
                        <span>Mobile Optimized</span>
                    </div>
                    <div class="care-suite-feature-item">
                        <i class="fas fa-chart-line"></i>
                        <span>Advanced Analytics</span>
                    </div>
                </div>
                
                <div class="care-suite-cta-buttons">
                    <button class="care-suite-btn care-suite-btn-primary" id="getStartedBtn">
                        <i class="fas fa-rocket"></i> Get Started Free
                    </button>
                    <button class="care-suite-btn care-suite-btn-secondary" id="requestDemoBtn">
                        <i class="fas fa-calendar-check"></i> Request Demo
                    </button>
                    <button class="care-suite-btn care-suite-btn-tertiary" id="viewFeaturesBtn">
                        <i class="fas fa-eye"></i> View Features
                    </button>
                </div>
            </div>
            
            <div class="care-suite-dashboard-preview">
                <div class="care-suite-dashboard-container">
                    <!-- Sidebar -->
                    <div class="care-suite-sidebar" id="careSuiteSidebar">
                        <div class="care-suite-sidebar-header">
                            <h3>CareSuite</h3>
                            <button class="care-suite-sidebar-toggle" id="careSuiteSidebarToggle">
                                <i class="fas fa-chevron-left"></i>
                            </button>
                        </div>
                        <ul class="care-suite-sidebar-nav" id="careSuiteSidebarNav">
                            <li class="care-suite-nav-item active" data-section="dashboard">
                                <i class="fas fa-tachometer-alt"></i>
                                <span>Dashboard</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="patients">
                                <i class="fas fa-user-injured"></i>
                                <span>Patients</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="labs">
                                <i class="fas fa-flask"></i>
                                <span>Labs</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="pharmacy">
                                <i class="fas fa-pills"></i>
                                <span>Pharmacy</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="emr">
                                <i class="fas fa-file-medical"></i>
                                <span>EMR</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="reports">
                                <i class="fas fa-chart-bar"></i>
                                <span>Reports</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="messages">
                                <i class="fas fa-comments"></i>
                                <span>Messages</span>
                                <span class="care-suite-notification-badge">3</span>
                            </li>
                            <li class="care-suite-nav-item" data-section="settings">
                                <i class="fas fa-cog"></i>
                                <span>Settings</span>
                            </li>
                        </ul>
                        <div class="care-suite-sidebar-footer">
                            <div>v2.4.1 • Updated today</div>
                        </div>
                    </div>
                    
                    <!-- Main Dashboard Content -->
                    <div class="care-suite-dashboard-content" id="careSuiteDashboardContent">
                        <div class="care-suite-dashboard-header">
                            <h2 id="careSuiteDashboardTitle">Dashboard Overview</h2>
                            <div class="care-suite-dashboard-controls">
                                <input type="text" class="care-suite-search-box" placeholder="Search patients..." id="careSuiteSearchBox">
                                <button class="care-suite-btn care-suite-btn-tertiary" id="careSuiteNotificationsBtn">
                                    <i class="fas fa-bell"></i>
                                    <span class="care-suite-notification-badge">5</span>
                                </button>
                                <div class="care-suite-date-display" id="careSuiteCurrentDate">Monday, October 23, 2023</div>
                            </div>
                        </div>
                        
                        <!-- Widgets Grid -->
                        <div class="care-suite-widgets-grid">
                            <div class="care-suite-widget" id="patientsWidget">
                                <div class="care-suite-widget-header">
                                    <div class="care-suite-widget-title">Active Patients</div>
                                    <div class="care-suite-widget-actions">
                                        <button class="care-suite-widget-action-btn" title="Refresh">
                                            <i class="fas fa-sync-alt"></i>
                                        </button>
                                        <button class="care-suite-widget-action-btn" title="View Details">
                                            <i class="fas fa-external-link-alt"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="care-suite-widget-icon care-suite-icon-patients">
                                    <i class="fas fa-user-injured"></i>
                                </div>
                                <div class="care-suite-widget-value" id="careSuitePatientsCount">1,247</div>
                                <div class="care-suite-widget-change positive">
                                    <i class="fas fa-arrow-up"></i> 5.2% from last month
                                </div>
                            </div>
                            
                            <div class="care-suite-widget" id="labsWidget">
                                <div class="care-suite-widget-header">
                                    <div class="care-suite-widget-title">Pending Lab Results</div>
                                    <div class="care-suite-widget-actions">
                                        <button class="care-suite-widget-action-btn" title="Refresh">
                                            <i class="fas fa-sync-alt"></i>
                                        </button>
                                        <button class="care-suite-widget-action-btn" title="View Details">
                                            <i class="fas fa-external-link-alt"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="care-suite-widget-icon care-suite-icon-labs">
                                    <i class="fas fa-flask"></i>
                                </div>
                                <div class="care-suite-widget-value" id="careSuiteLabsCount">42</div>
                                <div class="care-suite-widget-change negative">
                                    <i class="fas fa-arrow-down"></i> 12% from last week
                                </div>
                            </div>
                            
                            <div class="care-suite-widget" id="prescriptionsWidget">
                                <div class="care-suite-widget-header">
                                    <div class="care-suite-widget-title">Prescriptions This Month</div>
                                    <div class="care-suite-widget-actions">
                                        <button class="care-suite-widget-action-btn" title="Refresh">
                                            <i class="fas fa-sync-alt"></i>
                                        </button>
                                        <button class="care-suite-widget-action-btn" title="View Details">
                                            <i class="fas fa-external-link-alt"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="care-suite-widget-icon care-suite-icon-prescriptions">
                                    <i class="fas fa-pills"></i>
                                </div>
                                <div class="care-suite-widget-value" id="careSuitePrescriptionsCount">328</div>
                                <div class="care-suite-widgetChange positive">
                                    <i class="fas fa-arrow-up"></i> 8.7% from last month
                                </div>
                            </div>
                            
                            <div class="care-suite-widget" id="appointmentsWidget">
                                <div class="care-suite-widget-header">
                                    <div class="care-suite-widget-title">Today's Appointments</div>
                                    <div class="care-suite-widget-actions">
                                        <button class="care-suite-widget-action-btn" title="Refresh">
                                            <i class="fas fa-sync-alt"></i>
                                        </button>
                                        <button class="care-suite-widget-action-btn" title="View Details">
                                            <i class="fas fa-external-link-alt"></i>
                                        </button>
                                    </div>
                                </div>
                                <div class="care-suite-widget-icon care-suite-icon-appointments">
                                    <i class="fas fa-calendar-check"></i>
                                </div>
                                <div class="care-suite-widget-value" id="careSuiteAppointmentsCount">18</div>
                                <div class="care-suite-widget-change">
                                    3 upcoming in next hour
                                </div>
                            </div>
                        </div>
                        
                        <!-- Calendar Widget -->
                        <div class="care-suite-calendar-widget">
                            <div class="care-suite-calendar-header">
                                <h3 id="careSuiteCalendarMonth">October 2023</h3>
                                <div class="care-suite-calendar-nav">
                                    <button id="careSuitePrevMonthBtn">
                                        <i class="fas fa-chevron-left"></i>
                                    </button>
                                    <button id="careSuiteTodayBtn">Today</button>
                                    <button id="careSuiteNextMonthBtn">
                                        <i class="fas fa-chevron-right"></i>
                                    </button>
                                </div>
                            </div>
                            <div class="care-suite-calendar-grid" id="careSuiteCalendarGrid"></div>
                        </div>
                        
                        <!-- Appointments List -->
                        <div class="care-suite-appointments-list" id="careSuiteAppointmentsList">
                            <div class="care-suite-appointments-header">
                                <h3>Today's Appointments</h3>
                                <button class="care-suite-btn care-suite-btn-tertiary" id="careSuiteAddAppointmentBtn">
                                    <i class="fas fa-plus"></i> Add Appointment
                                </button>
                            </div>
                            <div class="care-suite-appointments-container" id="careSuiteAppointmentsContainer"></div>
                        </div>
                    </div>
                </div>
                
                <!-- Mobile Preview -->
                <div class="care-suite-mobile-preview">
                    <div class="care-suite-mobile-header">
                        <div class="care-suite-mobile-time" id="careSuiteMobileTime">9:41 AM</div>
                        <div class="care-suite-mobile-icons">
                            <i class="fas fa-signal"></i>
                            <i class="fas fa-wifi"></i>
                            <i class="fas fa-battery-full"></i>
                        </div>
                    </div>
                    <div class="care-suite-mobile-content">
                        <h4 class="text-center mb-2">CareSuite Mobile</h4>
                        <div class="care-suite-mobile-stats">
                            <div class="care-suite-mobile-stat">
                                <div>
                                    <div class="care-suite-mobile-stat-value" id="careSuiteMobilePatientsCount">1,247</div>
                                    <div class="care-suite-mobile-stat-label">Active Patients</div>
                                </div>
                                <i class="fas fa-user-injured" style="color: #8CB369;"></i>
                            </div>
                            <div class="care-suite-mobile-stat">
                                <div>
                                    <div class="care-suite-mobile-stat-value" id="careSuiteMobileAppointmentsCount">18</div>
                                    <div class="care-suite-mobile-stat-label">Today's Appointments</div>
                                </div>
                                <i class="fas fa-calendar-check" style="color: #A37CC9;"></i>
                            </div>
                            <div class="care-suite-mobile-stat">
                                <div>
                                    <div class="care-suite-mobile-stat-value" id="careSuiteMobilePrescriptionsCount">328</div>
                                    <div class="care-suite-mobile-stat-label">Monthly Prescriptions</div>
                                </div>
                                <i class="fas fa-pills" style="color: #C17878;"></i>
                            </div>
                        </div>
                        <div class="mt-3">
                            <div class="care-suite-mobile-stat">
                                <div>
                                    <div class="care-suite-mobile-stat-value">12</div>
                                    <div class="care-suite-mobile-stat-label">Unread Messages</div>
                                </div>
                                <i class="fas fa-comments" style="color: #6C91C2;"></i>
                            </div>
                        </div>
                    </div>
                    <div class="care-suite-mobile-nav">
                        <div class="care-suite-mobile-nav-item active" data-mobile-section="dashboard">
                            <i class="fas fa-home"></i>
                            <span>Home</span>
                        </div>
                        <div class="care-suite-mobile-nav-item" data-mobile-section="patients">
                            <i class="fas fa-user-injured"></i>
                            <span>Patients</span>
                        </div>
                        <div class="care-suite-mobile-nav-item" data-mobile-section="calendar">
                            <i class="fas fa-calendar"></i>
                            <span>Calendar</span>
                        </div>
                        <div class="care-suite-mobile-nav-item" data-mobile-section="messages">
                            <i class="fas fa-comments"></i>
                            <span>Messages</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<style>
/* CareSuite Hero Section - Standalone CSS */
.care-suite-hero {
    position: relative;
    min-height: 100vh;
    display: flex;
    align-items: center;
    padding: 80px 0;
    background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
    font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, sans-serif;
}

.care-suite-container {
    max-width: 1400px;
    margin: 0 auto;
    padding: 0 20px;
    width: 100%;
}

.care-suite-hero-content {
    display: grid;
    grid-template-columns: 1fr 1.2fr;
    gap: 60px;
    align-items: center;
}

/* Hero Text Styles */
.care-suite-hero-text {
    animation: fadeInUp 0.8s cubic-bezier(0.175, 0.885, 0.32, 1.275) 0.2s both;
}

.care-suite-hero-text h1 {
    font-size: 3.2rem;
    font-weight: 800;
    line-height: 1.2;
    margin-bottom: 20px;
    background: linear-gradient(to right, #8CB369, #4a7c59);
    -webkit-background-clip: text;
    background-clip: text;
    color: transparent;
    font-family: 'Poppins', 'Inter', sans-serif;
}

.care-suite-hero-text p {
    font-size: 1.2rem;
    color: #6B7280;
    margin-bottom: 32px;
    max-width: 90%;
    line-height: 1.6;
}

/* Feature Items */
.care-suite-hero-features {
    display: flex;
    flex-wrap: wrap;
    gap: 20px;
    margin-bottom: 32px;
}

.care-suite-feature-item {
    display: flex;
    align-items: center;
    gap: 8px;
    padding: 8px 12px;
    background: rgba(140, 179, 105, 0.08);
    border-radius: 6px;
    font-size: 0.95rem;
    color: #8CB369;
    font-weight: 500;
}

.care-suite-feature-item i {
    font-size: 0.9rem;
}

/* Button Styles */
.care-suite-cta-buttons {
    display: flex;
    gap: 16px;
    flex-wrap: wrap;
}

.care-suite-btn {
    padding: 14px 28px;
    border-radius: 8px;
    font-weight: 600;
    font-size: 1rem;
    cursor: pointer;
    transition: all 0.3s ease;
    display: inline-flex;
    align-items: center;
    justify-content: center;
    gap: 8px;
    border: none;
    font-family: 'Inter', sans-serif;
}

.care-suite-btn-primary {
    background-color: #8CB369;
    color: #FFFFFF;
    box-shadow: 0 4px 12px rgba(140, 179, 105, 0.3);
}

.care-suite-btn-primary:hover {
    background-color: #5B8C5A;
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(140, 179, 105, 0.4);
}

.care-suite-btn-secondary {
    background-color: transparent;
    color: #8CB369;
    border: 2px solid #8CB369;
}

.care-suite-btn-secondary:hover {
    background-color: rgba(140, 179, 105, 0.08);
    transform: translateY(-2px);
}

.care-suite-btn-tertiary {
    background-color: #FFFFFF;
    color: #111827;
    border: 1px solid #E5E7EB;
}

.care-suite-btn-tertiary:hover {
    background-color: #E5E7EB;
    transform: translateY(-2px);
}

/* Dashboard Preview */
.care-suite-dashboard-preview {
    position: relative;
    animation: fadeInUp 0.8s cubic-bezier(0.175, 0.885, 0.32, 1.275) 0.4s both;
}

.care-suite-dashboard-container {
    background: #FFFFFF;
    border-radius: 16px;
    box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
    overflow: hidden;
    position: relative;
    border: 1px solid #E5E7EB;
    height: 520px;
    display: flex;
}

/* Sidebar */
.care-suite-sidebar {
    width: 220px;
    background-color: #F9FAFB;
    border-right: 1px solid #E5E7EB;
    padding: 24px 0;
    display: flex;
    flex-direction: column;
    transition: all 0.3s ease;
    position: relative;
}

.care-suite-sidebar.collapsed {
    width: 60px;
}

.care-suite-sidebar.collapsed .care-suite-sidebar-header h3,
.care-suite-sidebar.collapsed .care-suite-nav-item span,
.care-suite-sidebar.collapsed .care-suite-sidebar-footer {
    display: none;
}

.care-suite-sidebar.collapsed .care-suite-sidebar-header {
    padding: 0 10px 24px;
    justify-content: center;
}

.care-suite-sidebar-header {
    padding: 0 20px 24px;
    border-bottom: 1px solid #E5E7EB;
    margin-bottom: 16px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    position: relative;
}

.care-suite-sidebar-header h3 {
    color: #8CB369;
    font-size: 1.3rem;
    font-weight: 700;
}

.care-suite-sidebar-toggle {
    background: none;
    border: none;
    color: #6B7280;
    cursor: pointer;
    padding: 4px;
    border-radius: 4px;
    transition: all 0.2s ease;
    display: flex;
    align-items: center;
    justify-content: center;
}

.care-suite-sidebar-toggle:hover {
    background-color: rgba(0, 0, 0, 0.05);
    color: #8CB369;
}

.care-suite-sidebar-nav {
    list-style: none;
    flex-grow: 1;
    padding: 0;
    margin: 0;
}

.care-suite-nav-item {
    padding: 12px 20px;
    display: flex;
    align-items: center;
    gap: 12px;
    cursor: pointer;
    transition: all 0.2s ease;
    border-left: 4px solid transparent;
    color: #6B7280;
    font-weight: 500;
    position: relative;
}

.care-suite-sidebar.collapsed .care-suite-nav-item {
    padding: 12px 10px;
    justify-content: center;
}

.care-suite-nav-item:hover {
    background-color: rgba(140, 179, 105, 0.08);
    color: #8CB369;
}

.care-suite-nav-item.active {
    background-color: rgba(140, 179, 105, 0.12);
    color: #8CB369;
    border-left-color: #8CB369;
    font-weight: 600;
}

.care-suite-nav-item i {
    width: 20px;
    text-align: center;
    flex-shrink: 0;
}

.care-suite-sidebar-footer {
    padding: 20px;
    border-top: 1px solid #E5E7EB;
    font-size: 0.85rem;
    color: #6B7280;
    text-align: center;
}

/* Dashboard Content */
.care-suite-dashboard-content {
    flex: 1;
    padding: 24px;
    overflow-y: auto;
    transition: all 0.3s ease;
}

.care-suite-dashboard-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 24px;
}

.care-suite-dashboard-header h2 {
    font-size: 1.5rem;
    color: #111827;
    font-weight: 600;
}

.care-suite-dashboard-controls {
    display: flex;
    gap: 12px;
    align-items: center;
}

.care-suite-date-display {
    color: #6B7280;
    font-weight: 500;
}

.care-suite-search-box {
    padding: 8px 12px;
    border: 1px solid #E5E7EB;
    border-radius: 6px;
    width: 200px;
    font-size: 0.95rem;
    transition: all 0.2s ease;
}

.care-suite-search-box:focus {
    outline: none;
    border-color: #8CB369;
    box-shadow: 0 0 0 3px rgba(140, 179, 105, 0.1);
}

/* Widgets Grid */
.care-suite-widgets-grid {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 20px;
    margin-bottom: 24px;
}

.care-suite-widget {
    background-color: #F9FAFB;
    border-radius: 12px;
    padding: 20px;
    border: 1px solid #E5E7EB;
    transition: all 0.3s ease;
    cursor: pointer;
    position: relative;
}

.care-suite-widget:hover {
    transform: translateY(-4px);
    box-shadow: 0 8px 20px rgba(0, 0, 0, 0.08);
    border-color: #8CB369;
}

.care-suite-widget-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
}

.care-suite-widget-title {
    font-weight: 600;
    color: #111827;
}

.care-suite-widget-actions {
    display: flex;
    gap: 8px;
}

.care-suite-widget-action-btn {
    background: none;
    border: none;
    color: #6B7280;
    cursor: pointer;
    padding: 4px;
    border-radius: 4px;
    transition: all 0.2s ease;
}

.care-suite-widget-action-btn:hover {
    background-color: rgba(0, 0, 0, 0.05);
    color: #8CB369;
}

.care-suite-widget-icon {
    width: 40px;
    height: 40px;
    border-radius: 8px;
    display: flex;
    align-items: center;
    justify-content: center;
    color: #FFFFFF;
    font-size: 1.2rem;
    margin-bottom: 12px;
}

.care-suite-icon-patients {
    background-color: #8CB369;
}

.care-suite-icon-labs {
    background-color: #6C91C2;
}

.care-suite-icon-prescriptions {
    background-color: #C17878;
}

.care-suite-icon-appointments {
    background-color: #A37CC9;
}

.care-suite-widget-value {
    font-size: 2rem;
    font-weight: 700;
    color: #111827;
    margin-bottom: 8px;
}

.care-suite-widget-change {
    font-size: 0.9rem;
    color: #6B7280;
}

.care-suite-widget-change.positive {
    color: #10B981;
}

.care-suite-widget-change.negative {
    color: #EF4444;
}

/* Calendar Widget */
.care-suite-calendar-widget {
    background-color: #F9FAFB;
    border-radius: 12px;
    padding: 20px;
    border: 1px solid #E5E7EB;
    margin-bottom: 24px;
}

.care-suite-calendar-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
}

.care-suite-calendar-nav {
    display: flex;
    gap: 12px;
}

.care-suite-calendar-nav button {
    background: transparent;
    border: 1px solid #E5E7EB;
    border-radius: 6px;
    width: 36px;
    height: 36px;
    display: flex;
    align-items: center;
    justify-content: center;
    cursor: pointer;
    color: #6B7280;
    transition: all 0.2s ease;
}

.care-suite-calendar-nav button:hover {
    background-color: rgba(140, 179, 105, 0.08);
    color: #8CB369;
}

.care-suite-calendar-grid {
    display: grid;
    grid-template-columns: repeat(7, 1fr);
    gap: 8px;
}

.care-suite-calendar-day {
    height: 36px;
    display: flex;
    align-items: center;
    justify-content: center;
    border-radius: 6px;
    font-weight: 500;
    cursor: pointer;
    transition: all 0.2s ease;
    position: relative;
}

.care-suite-calendar-day:hover {
    background-color: rgba(140, 179, 105, 0.1);
}

.care-suite-calendar-day.selected {
    background-color: #8CB369;
    color: #FFFFFF;
}

.care-suite-calendar-day.today {
    background-color: rgba(140, 179, 105, 0.2);
    color: #8CB369;
    font-weight: 600;
}

.care-suite-calendar-day.has-appointment::after {
    content: '';
    position: absolute;
    bottom: 4px;
    width: 4px;
    height: 4px;
    background-color: #8CB369;
    border-radius: 50%;
}

.care-suite-calendar-day.other-month {
    color: #6B7280;
    opacity: 0.6;
}

.care-suite-calendar-day-name {
    height: 36px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: 600;
    color: #6B7280;
    font-size: 0.9rem;
}

/* Appointments List */
.care-suite-appointments-list {
    background-color: #F9FAFB;
    border-radius: 12px;
    padding: 20px;
    border: 1px solid #E5E7EB;
}

.care-suite-appointments-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
}

.care-suite-appointment-item {
    display: flex;
    justify-content: space-between;
    align-items: center;
    padding: 12px;
    border-bottom: 1px solid #E5E7EB;
    transition: all 0.2s ease;
}

.care-suite-appointment-item:hover {
    background-color: rgba(140, 179, 105, 0.05);
}

.care-suite-appointment-item:last-child {
    border-bottom: none;
}

.care-suite-appointment-info {
    display: flex;
    flex-direction: column;
    gap: 4px;
}

.care-suite-appointment-time {
    font-weight: 600;
    color: #111827;
}

.care-suite-appointment-patient {
    color: #6B7280;
    font-size: 0.9rem;
}

.care-suite-appointment-status {
    padding: 4px 8px;
    border-radius: 12px;
    font-size: 0.8rem;
    font-weight: 500;
}

.care-suite-status-confirmed {
    background-color: rgba(16, 185, 129, 0.1);
    color: #10B981;
}

.care-suite-status-pending {
    background-color: rgba(245, 158, 11, 0.1);
    color: #F59E0B;
}

/* Mobile Preview */
.care-suite-mobile-preview {
    position: absolute;
    bottom: -30px;
    right: -30px;
    width: 220px;
    height: 420px;
    background-color: #FFFFFF;
    border-radius: 24px;
    box-shadow: 0 20px 40px rgba(0, 0, 0, 0.15);
    border: 8px solid #000000;
    padding: 16px;
    display: flex;
    flex-direction: column;
    animation: float 6s ease-in-out infinite;
    z-index: 10;
}

.care-suite-mobile-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 20px;
}

.care-suite-mobile-time {
    font-weight: 600;
    font-size: 0.9rem;
    color: #111827;
}

.care-suite-mobile-icons {
    display: flex;
    gap: 4px;
    color: #111827;
}

.care-suite-mobile-content {
    flex: 1;
    overflow-y: auto;
}

.care-suite-mobile-stats {
    display: flex;
    flex-direction: column;
    gap: 12px;
}

.care-suite-mobile-stat {
    background-color: #F9FAFB;
    border-radius: 10px;
    padding: 12px;
    display: flex;
    align-items: center;
    justify-content: space-between;
}

.care-suite-mobile-stat-value {
    font-weight: 700;
    font-size: 1.2rem;
    color: #111827;
}

.care-suite-mobile-stat-label {
    font-size: 0.8rem;
    color: #6B7280;
}

.care-suite-mobile-nav {
    display: flex;
    justify-content: space-around;
    padding: 12px 0;
    border-top: 1px solid #E5E7EB;
}

.care-suite-mobile-nav-item {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 4px;
    color: #6B7280;
    font-size: 0.8rem;
    cursor: pointer;
    transition: all 0.2s ease;
}

.care-suite-mobile-nav-item.active {
    color: #8CB369;
}

.care-suite-mobile-nav-item:hover {
    color: #8CB369;
}

/* Dashboard Callout */
.dashboard-callout {
    position: absolute;
    top: 20px;
    left: 50%;
    transform: translateX(-50%);
    z-index: 100;
    background: rgba(255, 255, 255, 0.95);
    border: 2px solid #8CB369;
    border-radius: 12px;
    padding: 12px 20px;
    box-shadow: 0 10px 30px rgba(140, 179, 105, 0.3);
    backdrop-filter: blur(10px);
    animation: pulse-callout 2s infinite;
}

.callout-container {
    display: flex;
    align-items: center;
    gap: 12px;
}

.callout-content {
    display: flex;
    align-items: center;
    gap: 8px;
    color: #8CB369;
    font-weight: 600;
    font-size: 0.95rem;
}

.callout-arrow {
    margin-left: 8px;
    animation: bounce 1.5s infinite;
}

.callout-close {
    background: none;
    border: none;
    color: #6B7280;
    cursor: pointer;
    padding: 4px;
    border-radius: 4px;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: all 0.2s ease;
}

.callout-close:hover {
    background: rgba(140, 179, 105, 0.1);
    color: #8CB369;
}

/* Notification Badge */
.care-suite-notification-badge {
    position: absolute;
    top: -5px;
    right: -5px;
    background-color: #EF4444;
    color: white;
    font-size: 0.7rem;
    width: 18px;
    height: 18px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
}

/* Animations */
@keyframes fadeInUp {
    from {
        opacity: 0;
        transform: translateY(30px);
    }
    to {
        opacity: 1;
        transform: translateY(0);
    }
}

@keyframes fadeIn {
    from { opacity: 0; }
    to { opacity: 1; }
}

@keyframes float {
    0%, 100% {
        transform: translateY(0);
    }
    50% {
        transform: translateY(-15px);
    }
}

@keyframes pulse-callout {
    0%, 100% {
        transform: translateX(-50%) translateY(0);
        box-shadow: 0 10px 30px rgba(140, 179, 105, 0.3);
    }
    50% {
        transform: translateX(-50%) translateY(-5px);
        box-shadow: 0 15px 40px rgba(140, 179, 105, 0.4);
    }
}

@keyframes bounce {
    0%, 100% {
        transform: translateY(0);
    }
    50% {
        transform: translateY(5px);
    }
}

@keyframes spin {
    0% { transform: rotate(0deg); }
    100% { transform: rotate(360deg); }
}

@keyframes fadeOut {
    from { opacity: 1; transform: translateY(0); }
    to { opacity: 0; transform: translateY(-10px); }
}

/* Utility Classes */
.text-center {
    text-align: center;
}

.mb-2 {
    margin-bottom: 0.5rem;
}

.mt-3 {
    margin-top: 1rem;
}

/* Responsive Design */
@media (max-width: 1200px) {
    .care-suite-hero-content {
        grid-template-columns: 1fr;
        gap: 40px;
    }

    .care-suite-hero-text h1 {
        font-size: 2.8rem;
    }

    .care-suite-dashboard-preview {
        max-width: 800px;
        margin: 0 auto;
    }

    .care-suite-mobile-preview {
        right: 20px;
        bottom: -40px;
    }
}

@media (max-width: 768px) {
    .care-suite-hero-text h1 {
        font-size: 2.4rem;
    }

    .care-suite-hero-text p {
        font-size: 1.1rem;
    }

    .care-suite-dashboard-container {
        height: 460px;
    }

    .care-suite-sidebar {
        width: 180px;
    }

    .care-suite-widgets-grid {
        grid-template-columns: 1fr;
    }

    .care-suite-mobile-preview {
        display: none;
    }
}

@media (max-width: 576px) {
    .care-suite-hero {
        padding: 40px 0;
    }

    .care-suite-hero-text h1 {
        font-size: 2rem;
    }

    .care-suite-cta-buttons {
        flex-direction: column;
        align-items: flex-start;
    }

    .care-suite-dashboard-container {
        flex-direction: column;
        height: auto;
    }

    .care-suite-sidebar {
        width: 100%;
        flex-direction: row;
        padding: 16px 0;
        overflow-x: auto;
    }

    .care-suite-sidebar-header {
        display: none;
    }

    .care-suite-sidebar-nav {
        display: flex;
        flex-grow: 0;
    }

    .care-suite-nav-item {
        border-left: none;
        border-bottom: 4px solid transparent;
        white-space: nowrap;
    }

    .care-suite-nav-item.active {
        border-left-color: transparent;
        border-bottom-color: #8CB369;
    }
}
</style>




    <!-- Trusted By Section -->
    

    <!-- Roles Section -->
   	

    <!-- Specialties Section -->
    <section class="specialties-section">
        <div class="container">
            <div class="specialties-grid">
                <div class="animate-fade-in-left">
                    <h2 class="section-title text-left mb-4">
                        Smart Doctor Booking That Connects You to the Right Specialist
                    </h2>
                    <p class="text-gray-600 dark:text-gray-300 mb-8">
                        Discover the right doctor based on your needs and schedule appointments seamlessly.
                    </p>
                    <div class="grid grid-cols-1 sm:grid-cols-2 gap-4">
                        <!-- Cardiology -->
                        <div class="specialty-card animate-fade-in-up">
                            <div class="specialty-icon">
                                <span class="material-icons-outlined">favorite</span>
                            </div>
                            <h4 class="specialty-card-title">Cardiology</h4>
                            <p class="specialty-card-description">Comprehensive care for heart and cardiovascular health.</p>
                        </div>
                        
                        <!-- Neurology -->
                        <div class="specialty-card animate-fade-in-up" style="animation-delay: 0.1s">
                            <div class="specialty-icon">
                                <span class="material-icons-outlined">psychology</span>
                            </div>
                            <h4 class="specialty-card-title">Neurology</h4>
                            <p class="specialty-card-description">Expert treatment for brain, spine, and nervous system conditions.</p>
                        </div>
                    </div>
                </div>
                
                <div class="specialty-grid-inner animate-fade-in-right">
                    <!-- Orthopedics -->
                    <div class="specialty-card animate-fade-in-up" style="animation-delay: 0.2s">
                        <div class="specialty-icon">
                            <span class="material-icons-outlined">accessibility_new</span>
                        </div>
                        <h4 class="specialty-card-title">Orthopedics</h4>
                        <p class="specialty-card-description">Specialized care for bones, joints, muscles, and movement.</p>
                    </div>
                    
                    <!-- General Medicine -->
                    <div class="specialty-card animate-fade-in-up" style="animation-delay: 0.3s">
                        <div class="specialty-icon">
                            <span class="material-icons-outlined">medical_services</span>
                        </div>
                        <h4 class="specialty-card-title">General Medicine</h4>
                        <p class="specialty-card-description">Routine checkups, preventive care, and chronic condition management.</p>
                    </div>
                    
                    <!-- Dental Care -->
                    <div class="specialty-card animate-fade-in-up" style="animation-delay: 0.4s">
                        <div class="specialty-icon">
                            <span class="material-icons-outlined">clean_hands</span>
                        </div>
                        <h4 class="specialty-card-title">Dental Care</h4>
                        <p class="specialty-card-description">Preventive dental checkups and essential oral treatments.</p>
                    </div>
                    
                    <!-- Mental Health -->
                    <div class="specialty-card animate-fade-in-up" style="animation-delay: 0.5s">
                        <div class="specialty-icon">
                            <span class="material-icons-outlined">spa</span>
                        </div>
                        <h4 class="specialty-card-title">Mental Health</h4>
                        <p class="specialty-card-description">Compassionate care for mental and emotional well-being.</p>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- Appointments Section -->
    <section class="appointments-section">
        <div class="container">
            <div class="appointments-grid">
                <div class="appointments-image-container order-2 lg:order-1">
                    <div class="appointments-image-bg"></div>
                    <img src="uploads/medi_appointments.png" alt="Appointment software interface mockup" class="appointments-image">
                </div>
                <div class="order-1 lg:order-2 animate-fade-in-right">
                    <h2 class="section-title text-left mb-6">
                        Appointments at the Center of Everything
                    </h2>
                    <p class="text-gray-600 dark:text-gray-300 mb-6 leading-relaxed">
                        CareSuite creates a single, continuous flow where patient details, vitals, and prescriptions move seamlessly between roles.
                    </p>
                    <ul class="feature-list mb-8">
                        <li class="feature-item">
                            <span class="material-icons-outlined feature-icon">calendar_today</span>
                            Real-time appointment calendar
                        </li>
                        <li class="feature-item">
                            <span class="material-icons-outlined feature-icon">mark_email_read</span>
                            Automated SMS/Email notifications
                        </li>
                    </ul>
                    <a href="#" class="btn-primary">Book an Appointment</a>
                </div>
            </div>
        </div>
    </section>

    <!-- Workflow Section -->
    <section class="workflow-section">
        <div class="container">
            <div class="workflow-grid">
                <div class="animate-fade-in-left">
                    <h2 class="section-title text-left mb-6">
                        Made for Busy Desks and Focused Consultations
                    </h2>
                    <p class="text-gray-600 dark:text-gray-300 mb-8 leading-relaxed">
                        CareSuite reduces mental load across the hospital by:
                    </p>
                    <ul class="workflow-list">
                        <li class="workflow-item">
                            <span class="material-icons-outlined workflow-icon">check_circle</span>
                            <span class="text-gray-700 dark:text-gray-200">Eliminating repeated data entry</span>
                        </li>
                        <li class="workflow-item">
                            <span class="material-icons-outlined workflow-icon">check_circle</span>
                            <span class="text-gray-700 dark:text-gray-200">Showing clear appointment status at every stage</span>
                        </li>
                        <li class="workflow-item">
                            <span class="material-icons-outlined workflow-icon">check_circle</span>
                            <span class="text-gray-700 dark:text-gray-200">Keeping medical records structured and traceable</span>
                        </li>
                    </ul>
                </div>
                <div class="workflow-image-container">
                    <div class="workflow-image-bg"></div>
                    <img src="uploads/medi_chem.png" alt="Two doctors consulting over a tablet" class="workflow-image">
                </div>
            </div>
        </div>
    </section>

    <!-- Prescription Section -->
    <section class="prescription-section">
        <div class="container">
            <div class="prescription-grid">
                <div class="flex justify-center order-2 lg:order-1">
                    <img src="uploads/prescription1.jpg" alt="Two doctors consulting over a tablet" class="prescription-image">
                </div>
                <div class="order-1 lg:order-2 animate-fade-in-right">
                    <p class="text-lg md:text-xl text-gray-700 dark:text-gray-200 mb-8 leading-relaxed">
                        Vitals, measurements, and observations are updated in real time before the doctor consultation begins. Doctors view a fully prepared medical record the moment the appointment opens.
                    </p>
                    <div style="margin-top: 75px;" class="flex gap-4">
                        <a href="#" class="btn-primary">Get Started</a>
                        <a href="#" class="btn-secondary">Sign In</a>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <!-- CTA Section -->
    <section class="cta-section">
        <div class="cta-bg"></div>
        <div class="cta-image-container">
            <img src="uploads/CTA doctor.png" alt="Happy family with doctor" class="cta-image">
        </div>
        <div class="cta-form-container animate-fade-in-up">
            <div class="cta-form">
                <h3 class="cta-form-title">Book an Appointment</h3>
                <form class="cta-form-fields">
                    <input type="text" placeholder="Name" class="cta-input">
                    <input type="text" placeholder="Phone Number" class="cta-input">
                    <button type="submit" class="cta-button">Submit</button>
                </form>
            </div>
        </div>
    </section>

    <!-- Footer -->
    <footer>
        <div class="container">
            <div class="footer-grid">
                <div class="footer-col-2">
                    <h3 class="footer-title">CareSuite</h3>
                    <p class="footer-subtitle">
                        Seamless Healthcare Management, Simplified. Empowering healthcare providers with innovative technology solutions for better patient outcomes.
                    </p>
                </div>
                <div>
                    <h4 class="footer-col-title">Product</h4>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">Features</a></li>
                        <li><a href="#" class="footer-link">Core Functions</a></li>
                        <li><a href="#" class="footer-link">Workflow</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="footer-col-title">Company</h4>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">About Us</a></li>
                        <li><a href="#" class="footer-link">Careers</a></li>
                        <li><a href="#" class="footer-link">Testimonials</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="footer-col-title">Resources</h4>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">Documentation</a></li>
                        <li><a href="#" class="footer-link">API Reference</a></li>
                        <li><a href="#" class="footer-link">Help Center</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="footer-col-title">Legal</h4>
                    <ul class="footer-links">
                        <li><a href="#" class="footer-link">Privacy Policy</a></li>
                        <li><a href="#" class="footer-link">Terms of Service</a></li>
                        <li><a href="#" class="footer-link">HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>
            <div class="footer-divider">
                © 2023 CareSuite. All rights reserved.
            </div>
        </div>
    </footer>

    <!-- JavaScript for Interactivity -->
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
        
        // Announcement bar close
        const announcementClose = document.querySelector('.announcement-close');
        const announcementBar = document.querySelector('.announcement-bar');
        
        if (announcementClose && announcementBar) {
            announcementClose.addEventListener('click', () => {
                announcementBar.style.display = 'none';
                // Adjust header padding smoothly
                document.querySelector('.compact-nav').style.paddingTop = '12px';
                localStorage.setItem('announcementClosed', 'true');
            });
        }
        
        // Check if announcement was previously closed
        if (localStorage.getItem('announcementClosed') === 'true') {
            if (announcementBar) {
                announcementBar.style.display = 'none';
            }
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
        const darkModeToggle = document.getElementById('darkModeToggle');
        const darkModeIcon = document.getElementById('darkModeIcon');
        const body = document.body;
        
        darkModeToggle.addEventListener('click', () => {
            if (body.classList.contains('light-mode')) {
                body.classList.remove('light-mode');
                body.classList.add('dark-mode');
                darkModeIcon.textContent = 'light_mode';
                localStorage.setItem('theme', 'dark');
            } else {
                body.classList.remove('dark-mode');
                body.classList.add('light-mode');
                darkModeIcon.textContent = 'dark_mode';
                localStorage.setItem('theme', 'light');
            }
        });
        
        // Check for saved theme preference
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'dark') {
            body.classList.remove('light-mode');
            body.classList.add('dark-mode');
            darkModeIcon.textContent = 'light_mode';
        }
        
        // Mobile Menu Toggle
        const mobileMenuButton = document.getElementById('mobileMenuButton');
        const mobileMenu = document.getElementById('mobileMenu');
        
        mobileMenuButton.addEventListener('click', () => {
            mobileMenu.classList.toggle('active');
            
            // Change icon based on menu state
            const icon = mobileMenuButton.querySelector('.material-icons-outlined');
            if (mobileMenu.classList.contains('active')) {
                icon.textContent = 'close';
            } else {
                icon.textContent = 'menu';
            }
        });
        
        // Close mobile menu when clicking a link
        const mobileLinks = mobileMenu.querySelectorAll('a');
        mobileLinks.forEach(link => {
            link.addEventListener('click', () => {
                mobileMenu.classList.remove('active');
                mobileMenuButton.querySelector('.material-icons-outlined').textContent = 'menu';
            });
        });
        
        // Add scroll animations
        const observerOptions = {
            threshold: 0.1,
            rootMargin: '0px 0px -50px 0px'
        };
        
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('animate-fade-in-up');
                }
            });
        }, observerOptions);
        
        // Observe elements for scroll animations
        document.querySelectorAll('.role-card, .specialty-card, .feature-list, .workflow-list').forEach(el => {
            observer.observe(el);
        });
        
        // Add hover effect to cards
        const cards = document.querySelectorAll('.role-card, .specialty-card');
        cards.forEach(card => {
            card.addEventListener('mouseenter', () => {
                card.style.transform = 'translateY(-5px)';
            });
            
            card.addEventListener('mouseleave', () => {
                card.style.transform = 'translateY(0)';
            });
        });
    </script>
    <script>
// CareSuite Hero Section - Standalone JavaScript
document.addEventListener('DOMContentLoaded', function() {
    // Initialize current date
    const currentDate = new Date();
    updateDateDisplay(currentDate);
    updateMobileTime();
    
    // Sidebar toggle functionality
    const sidebar = document.getElementById('careSuiteSidebar');
    const sidebarToggle = document.getElementById('careSuiteSidebarToggle');
    
    if (sidebarToggle) {
        sidebarToggle.addEventListener('click', function() {
            sidebar.classList.toggle('collapsed');
            const icon = this.querySelector('i');
            if (sidebar.classList.contains('collapsed')) {
                icon.className = 'fas fa-chevron-right';
                showNotification('Sidebar collapsed');
            } else {
                icon.className = 'fas fa-chevron-left';
                showNotification('Sidebar expanded');
            }
        });
    }
    
    // Sidebar navigation
    const sidebarNavItems = document.querySelectorAll('.care-suite-nav-item');
    sidebarNavItems.forEach(item => {
        item.addEventListener('click', function() {
            // Remove active class from all items
            sidebarNavItems.forEach(i => i.classList.remove('active'));
            
            // Add active class to clicked item
            this.classList.add('active');
            
            // Update dashboard title
            const section = this.getAttribute('data-section');
            const dashboardTitle = document.getElementById('careSuiteDashboardTitle');
            if (dashboardTitle) {
                dashboardTitle.textContent = section.charAt(0).toUpperCase() + section.slice(1);
            }
            
            // Show notification
            const sectionNames = {
                dashboard: 'Dashboard Overview',
                patients: 'Patient Management',
                labs: 'Laboratory Results',
                pharmacy: 'Pharmacy Management',
                emr: 'Electronic Medical Records',
                reports: 'Analytics & Reports',
                messages: 'Secure Messaging',
                settings: 'System Settings'
            };


            
        });
    });
    
    // Widget interactions
    const widgets = document.querySelectorAll('.care-suite-widget');
    widgets.forEach(widget => {
        widget.addEventListener('click', function(e) {
            if (!e.target.closest('.care-suite-widget-actions')) {
                const widgetNames = {
                    patientsWidget: 'Active Patients',
                    labsWidget: 'Pending Lab Results',
                    prescriptionsWidget: 'Prescriptions This Month',
                    appointmentsWidget: "Today's Appointments"
                };
                
                showNotification('Viewing detailed analytics for ' + widgetNames[this.id]);
                
                // Add temporary active state
                this.style.transform = 'scale(0.98)';
                setTimeout(() => {
                    this.style.transform = '';
                }, 200);
            }
        });
    });
    
    // Calendar functionality
    let currentMonth = currentDate.getMonth();
    let currentYear = currentDate.getFullYear();
    
    const prevMonthBtn = document.getElementById('careSuitePrevMonthBtn');
    const nextMonthBtn = document.getElementById('careSuiteNextMonthBtn');
    const todayBtn = document.getElementById('careSuiteTodayBtn');
    const calendarGrid = document.getElementById('careSuiteCalendarGrid');
    const calendarMonth = document.getElementById('careSuiteCalendarMonth');
    
    // Initialize calendar
    if (calendarGrid) {
        renderCalendar(currentMonth, currentYear);
    }
    
    // Previous month button
    if (prevMonthBtn) {
        prevMonthBtn.addEventListener('click', function() {
            currentMonth--;
            if (currentMonth < 0) {
                currentMonth = 11;
                currentYear--;
            }
            renderCalendar(currentMonth, currentYear);
            showNotification('Navigated to previous month');
        });
    }
    
    // Next month button
    if (nextMonthBtn) {
        nextMonthBtn.addEventListener('click', function() {
            currentMonth++;
            if (currentMonth > 11) {
                currentMonth = 0;
                currentYear++;
            }
            renderCalendar(currentMonth, currentYear);
            showNotification('Navigated to next month');
        });
    }
    
    // Today button
    if (todayBtn) {
        todayBtn.addEventListener('click', function() {
            const now = new Date();
            currentMonth = now.getMonth();
            currentYear = now.getFullYear();
            renderCalendar(currentMonth, currentYear);
            showNotification('Returned to current month');
        });
    }
    
    // Appointments list
    const appointments = [
        { time: "09:00 AM", patient: "John Smith", status: "confirmed" },
        { time: "10:30 AM", patient: "Sarah Johnson", status: "confirmed" },
        { time: "11:45 AM", patient: "Robert Chen", status: "pending" },
        { time: "02:15 PM", patient: "Maria Garcia", status: "confirmed" },
        { time: "03:30 PM", patient: "James Wilson", status: "pending" }
    ];
    
    renderAppointments();
    
    // Add appointment button
    const addAppointmentBtn = document.getElementById('careSuiteAddAppointmentBtn');
    if (addAppointmentBtn) {
        addAppointmentBtn.addEventListener('click', function() {
            showNotification('Creating new appointment (Demo feature)');
        });
    }
    
    // Search box
    const searchBox = document.getElementById('careSuiteSearchBox');
    if (searchBox) {
        searchBox.addEventListener('input', function() {
            if (this.value.length > 2) {
                showNotification('Searching for: ' + this.value);
            }
        });
    }
    
    // Notifications button
    const notificationsBtn = document.getElementById('careSuiteNotificationsBtn');
    if (notificationsBtn) {
        notificationsBtn.addEventListener('click', function() {
            showNotification('You have 5 unread notifications');
        });
    }
    
    // Mobile navigation
    const mobileNavItems = document.querySelectorAll('.care-suite-mobile-nav-item');
    mobileNavItems.forEach(item => {
        item.addEventListener('click', function() {
            mobileNavItems.forEach(i => i.classList.remove('active'));
            this.classList.add('active');
            const section = this.getAttribute('data-mobile-section');
            showNotification(`Mobile: Switched to ${section} view`);
        });
    });
    
    // Get Started button
    const getStartedBtn = document.getElementById('getStartedBtn');
    if (getStartedBtn) {
        getStartedBtn.addEventListener('click', function() {
            showNotification('Starting your free trial... Redirecting to signup page.');
        });
    }
    
    // Request Demo button
    const requestDemoBtn = document.getElementById('requestDemoBtn');
    if (requestDemoBtn) {
        requestDemoBtn.addEventListener('click', function() {
            showNotification('Demo request form would open here.');
        });
    }
    
    // View Features button
    const viewFeaturesBtn = document.getElementById('viewFeaturesBtn');
    if (viewFeaturesBtn) {
        viewFeaturesBtn.addEventListener('click', function() {
            showNotification('Viewing all platform features...');
        });
    }
    
    // Dashboard callout close
    const calloutClose = document.getElementById('calloutClose');
    const dashboardCallout = document.querySelector('.dashboard-callout');
    
    if (calloutClose && dashboardCallout) {
        calloutClose.addEventListener('click', function() {
            dashboardCallout.style.display = 'none';
            localStorage.setItem('careSuiteCalloutClosed', 'true');
        });
    }
    
    // Check if callout was previously closed
    if (localStorage.getItem('careSuiteCalloutClosed') === 'true') {
        const callout = document.querySelector('.dashboard-callout');
        if (callout) {
            callout.style.display = 'none';
        }
    }
    
    // Update mobile time every minute
    setInterval(updateMobileTime, 60000);
    
    // Simulate data updates
    let patientsCount = 1247;
    setInterval(() => {
        patientsCount += Math.floor(Math.random() * 3) - 1;
        patientsCount = Math.max(1200, Math.min(1300, patientsCount));
        
        const patientsElement = document.getElementById('careSuitePatientsCount');
        const mobilePatientsElement = document.getElementById('careSuiteMobilePatientsCount');
        
        if (patientsElement) patientsElement.textContent = patientsCount;
        if (mobilePatientsElement) mobilePatientsElement.textContent = patientsCount;
        
        // Update appointments count occasionally
        if (Math.random() > 0.7) {
            const appointmentsCount = Math.floor(Math.random() * 5) + 15;
            const appointmentsElement = document.getElementById('careSuiteAppointmentsCount');
            const mobileAppointmentsElement = document.getElementById('careSuiteMobileAppointmentsCount');
            
            if (appointmentsElement) appointmentsElement.textContent = appointmentsCount;
            if (mobileAppointmentsElement) mobileAppointmentsElement.textContent = appointmentsCount;
        }
    }, 5000);
    
    // Functions
    function updateDateDisplay(date) {
        const dateElement = document.getElementById('careSuiteCurrentDate');
        if (dateElement) {
            const options = { weekday: 'long', year: 'numeric', month: 'long', day: 'numeric' };
            dateElement.textContent = date.toLocaleDateString('en-US', options);
        }
    }
    
    function updateMobileTime() {
        const now = new Date();
        const timeString = now.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit', hour12: true });
        const mobileTimeElement = document.getElementById('careSuiteMobileTime');
        if (mobileTimeElement) {
            mobileTimeElement.textContent = timeString;
        }
    }
    
    function renderCalendar(month, year) {
        if (!calendarGrid || !calendarMonth) return;
        
        // Update month display
        const monthNames = ["January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"];
        calendarMonth.textContent = `${monthNames[month]} ${year}`;
        
        // Clear calendar grid
        calendarGrid.innerHTML = '';
        
        // Add day names
        const dayNames = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
        dayNames.forEach(day => {
            const dayElement = document.createElement('div');
            dayElement.className = 'care-suite-calendar-day-name';
            dayElement.textContent = day;
            calendarGrid.appendChild(dayElement);
        });
        
        // Get first day of month
        const firstDay = new Date(year, month, 1);
        const startingDay = firstDay.getDay();
        
        // Get days in month
        const daysInMonth = new Date(year, month + 1, 0).getDate();
        
        // Get previous month days
        const prevMonthDays = new Date(year, month, 0).getDate();
        
        // Add previous month days
        for (let i = startingDay - 1; i >= 0; i--) {
            const dayElement = document.createElement('div');
            dayElement.className = 'care-suite-calendar-day other-month';
            dayElement.textContent = prevMonthDays - i;
            calendarGrid.appendChild(dayElement);
        }
        
        // Add current month days
        const today = new Date();
        const isCurrentMonth = today.getMonth() === month && today.getFullYear() === year;
        const appointmentDays = [5, 10, 15, 20, 25];
        
        for (let i = 1; i <= daysInMonth; i++) {
            const dayElement = document.createElement('div');
            dayElement.className = 'care-suite-calendar-day';
            dayElement.textContent = i;
            
            if (isCurrentMonth && i === today.getDate()) {
                dayElement.classList.add('today');
            }
            
            if (appointmentDays.includes(i)) {
                dayElement.classList.add('has-appointment');
            }
            
            dayElement.addEventListener('click', function() {
                document.querySelectorAll('.care-suite-calendar-day').forEach(day => {
                    day.classList.remove('selected');
                });
                this.classList.add('selected');
                showNotification(`Viewing appointments for ${monthNames[month]} ${i}, ${year}`);
            });
            
            calendarGrid.appendChild(dayElement);
        }
        
        // Calculate remaining cells
        const totalCells = 42;
        const remainingCells = totalCells - (startingDay + daysInMonth);
        
        // Add next month days
        for (let i = 1; i <= remainingCells; i++) {
            const dayElement = document.createElement('div');
            dayElement.className = 'care-suite-calendar-day other-month';
            dayElement.textContent = i;
            calendarGrid.appendChild(dayElement);
        }
    }
    
    function renderAppointments() {
        const container = document.getElementById('careSuiteAppointmentsContainer');
        if (!container) return;
        
        container.innerHTML = '';
        
        appointments.forEach(appointment => {
            const item = document.createElement('div');
            item.className = 'care-suite-appointment-item';
            
            item.innerHTML = `
                <div class="care-suite-appointment-info">
                    <div class="care-suite-appointment-time">${appointment.time}</div>
                    <div class="care-suite-appointment-patient">${appointment.patient}</div>
                </div>
                <div class="care-suite-appointment-status care-suite-status-${appointment.status}">
                    ${appointment.status.charAt(0).toUpperCase() + appointment.status.slice(1)}
                </div>
            `;
            
            item.addEventListener('click', function() {
                showNotification(`Viewing appointment for ${appointment.patient} at ${appointment.time}`);
            });
            
            container.appendChild(item);
        });
    }
    
    function showNotification(message) {
        // Create notification element
        const notification = document.createElement('div');
        notification.className = 'care-suite-notification';
        notification.textContent = message;
        notification.style.cssText = `
            position: fixed;
            top: 20px;
            right: 20px;
            background-color: #8CB369;
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
            z-index: 1000;
            font-weight: 500;
            animation: fadeInUp 0.3s ease;
            font-family: 'Inter', sans-serif;
        `;
        
        document.body.appendChild(notification);
        
        setTimeout(() => {
            notification.style.animation = 'fadeOut 0.3s ease';
            setTimeout(() => {
                if (document.body.contains(notification)) {
                    document.body.removeChild(notification);
                }
            }, 300);
        }, 3000);
    }
    
    // Welcome notification
    setTimeout(() => {
        showNotification('Welcome to CareSuite! Explore the interactive healthcare dashboard.');
    }, 1000);
});
</script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/three.js/r134/three.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/vanta@latest/dist/vanta.net.min.js"></script>
    
    <!-- ... (keep all your existing sections: specialties-section, appointments-section, etc.) ... -->

    <!-- JavaScript -->
    <script>
        // Dark Mode Toggle
        const darkModeToggle = document.getElementById('darkModeToggle');
        const darkModeIcon = document.getElementById('darkModeIcon');
        const body = document.body;
        
        darkModeToggle.addEventListener('click', () => {
            if (body.classList.contains('light-mode')) {
                body.classList.remove('light-mode');
                body.classList.add('dark-mode');
                darkModeIcon.textContent = 'light_mode';
                localStorage.setItem('theme', 'dark');
            } else {
                body.classList.remove('dark-mode');
                body.classList.add('light-mode');
                darkModeIcon.textContent = 'dark_mode';
                localStorage.setItem('theme', 'light');
            }
        });
        
        // Check for saved theme preference
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'dark') {
            body.classList.remove('light-mode');
            body.classList.add('dark-mode');
            darkModeIcon.textContent = 'light_mode';
        }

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
            
            // Dashboard callout close
            const calloutClose = document.querySelector('.callout-close');
            const dashboardCallout = document.querySelector('.dashboard-callout');
            
            if (calloutClose && dashboardCallout) {
                calloutClose.addEventListener('click', function() {
                    dashboardCallout.style.display = 'none';
                    localStorage.setItem('careSuiteCalloutClosed', 'true');
                });
            }
            
            // Check if callout was previously closed
            if (localStorage.getItem('careSuiteCalloutClosed') === 'true') {
                const callout = document.querySelector('.dashboard-callout');
                if (callout) {
                    callout.style.display = 'none';
                }
            }
        });
    </script>
</body>
</html>