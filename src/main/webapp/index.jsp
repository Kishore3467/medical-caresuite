<%@ page language="java" contentType="text/html; charset=UTF-8" %>
    <!DOCTYPE html>
    <html lang="en">

    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>CareSuite - Healthcare Connected</title>
        <!-- Google Fonts -->
        <link
            href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap"
            rel="stylesheet">
        <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
        <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

        <!-- Animation Libraries -->
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/gsap.min.js"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/ScrollTrigger.min.js"></script>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/gsap/3.12.2/ScrollToPlugin.min.js"></script>

        <!-- Custom CSS -->
        <style>
            /* CSS Variables for Theme */
            :root {
                --primary: #2E7D32;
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

            h1,
            h2,
            h3,
            h4,
            h5,
            h6 {
                font-family: 'Poppins', sans-serif;
                font-weight: 700;
                color: var(--text-color);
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

            /* Utility Classes */
            .text-center {
                text-align: center;
            }

            .text-left {
                text-align: left;
            }

            .text-right {
                text-align: right;
            }

            .d-flex {
                display: flex;
            }

            .align-items-center {
                align-items: center;
            }

            .justify-content-center {
                justify-content: center;
            }

            .justify-content-between {
                justify-content: space-between;
            }

            .flex-column {
                flex-direction: column;
            }

            .flex-wrap {
                flex-wrap: wrap;
            }

            .gap-1 {
                gap: 0.25rem;
            }

            .gap-2 {
                gap: 0.5rem;
            }

            .gap-3 {
                gap: 0.75rem;
            }

            .gap-4 {
                gap: 1rem;
            }

            .gap-5 {
                gap: 1.25rem;
            }

            .gap-6 {
                gap: 1.5rem;
            }

            .mb-1 {
                margin-bottom: 0.25rem;
            }

            .mb-2 {
                margin-bottom: 0.5rem;
            }

            .mb-3 {
                margin-bottom: 0.75rem;
            }

            .mb-4 {
                margin-bottom: 1rem;
            }

            .mb-5 {
                margin-bottom: 1.25rem;
            }

            .mb-6 {
                margin-bottom: 1.5rem;
            }

            .mb-8 {
                margin-bottom: 2rem;
            }

            .mb-10 {
                margin-bottom: 2.5rem;
            }

            .mb-12 {
                margin-bottom: 3rem;
            }

            .mt-1 {
                margin-top: 0.25rem;
            }

            .mt-2 {
                margin-top: 0.5rem;
            }

            .mt-3 {
                margin-top: 0.75rem;
            }

            .mt-4 {
                margin-top: 1rem;
            }

            .mt-5 {
                margin-top: 1.25rem;
            }

            .mt-6 {
                margin-top: 1.5rem;
            }

            .mt-8 {
                margin-top: 2rem;
            }

            .mt-10 {
                margin-top: 2.5rem;
            }

            .ms-1 {
                margin-left: 0.25rem;
            }

            .ms-2 {
                margin-left: 0.5rem;
            }

            .ms-3 {
                margin-left: 0.75rem;
            }

            .ms-4 {
                margin-left: 1rem;
            }

            .me-1 {
                margin-right: 0.25rem;
            }

            .me-2 {
                margin-right: 0.5rem;
            }

            .me-3 {
                margin-right: 0.75rem;
            }

            .me-4 {
                margin-right: 1rem;
            }

            .p-1 {
                padding: 0.25rem;
            }

            .p-2 {
                padding: 0.5rem;
            }

            .p-3 {
                padding: 0.75rem;
            }

            .p-4 {
                padding: 1rem;
            }

            .p-5 {
                padding: 1.25rem;
            }

            .position-relative {
                position: relative;
            }

            .position-absolute {
                position: absolute;
            }

            .w-100 {
                width: 100%;
            }

            .h-100 {
                height: 100%;
            }

            .text-primary {
                color: var(--primary) !important;
            }

            .text-muted {
                color: var(--text-gray-color) !important;
            }

            .text-white {
                color: #FFFFFF !important;
            }

            .text-dark {
                color: #111827 !important;
            }

            .bg-primary {
                background-color: var(--primary) !important;
            }

            .bg-surface {
                background-color: var(--surface-color) !important;
            }

            .bg-white {
                background-color: #FFFFFF !important;
            }

            .font-bold {
                font-weight: 700 !important;
            }

            .font-semibold {
                font-weight: 600 !important;
            }

            .font-medium {
                font-weight: 500 !important;
            }

            .text-sm {
                font-size: 0.875rem !important;
            }

            .text-base {
                font-size: 1rem !important;
            }

            .text-lg {
                font-size: 1.125rem !important;
            }

            .text-xl {
                font-size: 1.25rem !important;
            }

            .text-2xl {
                font-size: 1.5rem !important;
            }

            .text-3xl {
                font-size: 1.875rem !important;
            }

            .text-4xl {
                font-size: 2.25rem !important;
            }

            .display-1 {
                font-size: 5rem !important;
            }

            .display-2 {
                font-size: 4rem !important;
            }

            .display-3 {
                font-size: 3.5rem !important;
            }

            .display-4 {
                font-size: 3rem !important;
            }

            .tracking-widest {
                letter-spacing: 0.1em;
            }

            .uppercase {
                text-transform: uppercase;
            }

            .list-unstyled {
                list-style: none;
                padding: 0;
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
            .logo-section {
                display: flex;
                align-items: center;
                gap: 12px;
            }

            .logo {
                display: flex;
                align-items: center;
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
                color: var(--text-color);
                animation: titleGlow 3s ease-in-out infinite;
            }

            .hero-title span {
                color: var(--primary);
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
                background: linear-gradient(90deg, transparent, var(--primary), transparent);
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
                border: 2px solid rgba(140, 179, 105, 0.15);
                background: rgba(140, 179, 105, 0.03);
                animation: enhanced-ripple-pulse 4s infinite ease-in-out;
            }

            .r1 {
                width: 600px;
                height: 600px;
                border-width: 3px;
                border-color: rgba(140, 179, 105, 0.2);
                box-shadow: 0 0 50px rgba(140, 179, 105, 0.1);
            }

            .r2 {
                width: 800px;
                height: 800px;
                animation-delay: 1s;
                opacity: 0.7;
                border-width: 2px;
                border-color: rgba(140, 179, 105, 0.15);
                box-shadow: 0 0 70px rgba(140, 179, 105, 0.08);
            }

            .r3 {
                width: 1000px;
                height: 1000px;
                animation-delay: 2s;
                opacity: 0.5;
                border-color: rgba(140, 179, 105, 0.1);
                border-width: 1px;
                box-shadow: 0 0 90px rgba(140, 179, 105, 0.05);
            }

            @keyframes enhanced-ripple-pulse {
                0% {
                    transform: scale(0.95);
                    opacity: 0.3;
                    border-color: rgba(140, 179, 105, 0.3);
                }

                50% {
                    transform: scale(1.05);
                    opacity: 0.8;
                    border-color: rgba(140, 179, 105, 0.6);
                    box-shadow: 0 0 80px rgba(140, 179, 105, 0.4);
                }

                100% {
                    transform: scale(0.95);
                    opacity: 0.3;
                    border-color: rgba(140, 179, 105, 0.3);
                }
            }

            @keyframes titleGlow {

                0%,
                100% {
                    text-shadow: 0 0 20px rgba(140, 179, 105, 0.1);
                }

                50% {
                    text-shadow: 0 0 40px rgba(140, 179, 105, 0.3);
                }
            }

            @keyframes underlinePulse {

                0%,
                100% {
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
                stroke: var(--primary);
                stroke-width: 4;
                stroke-dasharray: 2000;
                stroke-dashoffset: 2000;
                filter: drop-shadow(0 0 10px var(--primary));
                animation: enhancedHeartbeat 4s linear infinite;
            }

            .heartbeat-glow {
                fill: none;
                stroke: rgba(140, 179, 105, 0.3);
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

                0%,
                100% {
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

                0%,
                100% {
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
                background: linear-gradient(180deg, var(--primary) 0%, #298500 100%);
                animation: activeBarPulse 1.5s ease-in-out infinite;
            }

            @keyframes barPulse {

                0%,
                100% {
                    opacity: 0.7;
                }

                50% {
                    opacity: 1;
                }
            }

            @keyframes activeBarPulse {

                0%,
                100% {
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
                color: var(--text-gray-color);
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
                color: var(--primary);
                transform: scale(1.2);
            }

            .video-btn-end {
                color: #ef4444;
                transform: rotate(135deg);
                font-size: 1.4rem;
            }

            @keyframes iconPulse {

                0%,
                100% {
                    transform: scale(1);
                }

                50% {
                    transform: scale(1.1);
                }
            }

            /* Enhanced Green Cross Icons */
            .icon-plus {
                position: absolute;
                color: var(--primary);
                background: white;
                border: 1px solid var(--primary);
                width: 40px;
                height: 40px;
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.5rem;
                box-shadow: 0 4px 10px rgba(140, 179, 105, 0.15);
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
                fill: var(--primary);
                opacity: 0.9;
                animation: shapePulse 4s ease-in-out infinite;
            }

            .shape-overlay {
                fill: rgba(140, 179, 105, 0.4);
                opacity: 0.4;
                animation: shapePulse 4s ease-in-out infinite reverse;
            }

            @keyframes shapePulse {

                0%,
                100% {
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
                border: 2px solid var(--primary);
                border-radius: 12px;
                padding: 12px 20px;
                box-shadow: 0 10px 30px rgba(140, 179, 105, 0.3);
                backdrop-filter: blur(10px);
                animation: enhancedPulseCallout 2.5s infinite;
            }

            .callout-content {
                display: flex;
                align-items: center;
                gap: 8px;
                color: var(--primary);
                font-weight: 600;
                font-size: 0.95rem;
            }

            .callout-arrow {
                margin-left: 8px;
                animation: enhancedBounce 1.5s infinite;
            }

            @keyframes enhancedPulseCallout {

                0%,
                100% {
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

            .callout-close {
                background: none;
                border: none;
                color: var(--text-gray-color);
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
                color: var(--primary);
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

                0%,
                100% {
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
                margin-bottom: -120px;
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

            /* --- Elite Section Styles (Post-Dashboard) --- */

            .elite-ticker {
                background: var(--primary);
                padding: 30px 0;
                transform: rotate(-1.5deg) scale(1.05);
                margin: 80px 0;
                overflow: hidden;
                white-space: nowrap;
                box-shadow: 0 10px 40px rgba(0, 0, 0, 0.2);
            }

            .ticker-wrap {
                display: inline-block;
                animation: ticker-move 30s linear infinite;
            }

            .ticker-item {
                display: inline-block;
                padding: 0 40px;
                font-size: 2rem;
                font-weight: 900;
                color: white;
                text-transform: uppercase;
                letter-spacing: 2px;
            }

            @keyframes ticker-move {
                0% {
                    transform: translateX(0);
                }

                100% {
                    transform: translateX(-50%);
                }
            }

            /* Advanced Workflow Section */
            .elite-workflow {
                position: relative;
            }

            .workflow-cards-container {
                display: grid;
                grid-template-columns: repeat(3, 1fr);
                gap: 30px;
                perspective: 1000px;
            }

            .elite-workflow-card {
                background: var(--surface-color);
                padding: 40px;
                border-radius: 24px;
                border: 1px solid var(--border-color);
                transition: transform 0.6s cubic-bezier(0.23, 1, 0.32, 1);
                transform-style: preserve-3d;
                cursor: pointer;
                color: var(--text-color);
            }

            .elite-workflow-card:hover {
                transform: rotateY(10deg) rotateX(10deg) translateY(-10px);
                border-color: var(--primary);
                box-shadow: 0 20px 50px rgba(0, 0, 0, 0.1);
            }

            /* Interactive Features Gallery */
            .expert-interactive-gallery {
                padding: 150px 0;
                background: var(--background-color);
                overflow: hidden;
            }

            .gallery-container {
                display: flex;
                height: 70vh;
                min-height: 500px;
                width: 100%;
                max-width: 1600px;
                margin: 0 auto;
                gap: 20px;
                border-radius: 40px;
                padding: 0 40px;
            }

            .gallery-panel {
                position: relative;
                flex: 1;
                border-radius: 30px;
                overflow: hidden;
                cursor: pointer;
                background: #111;
                transition: flex 0.7s cubic-bezier(0.2, 0.8, 0.2, 1);
            }

            .gallery-panel:nth-child(1) {
                flex: 4;
            }

            /* Default open first panel */
            .gallery-panel:hover {
                flex: 4;
            }

            .gallery-container:hover .gallery-panel:not(:hover) {
                flex: 1;
            }

            .gallery-img {
                position: absolute;
                top: 0;
                left: 0;
                width: 100%;
                height: 100%;
                object-fit: cover;
                opacity: 0.4;
                transition: opacity 0.5s ease, transform 1s ease;
                filter: grayscale(80%);
            }

            .gallery-panel:hover .gallery-img,
            .gallery-panel:nth-child(1):not(:hover) .gallery-img {
                opacity: 0.8;
                transform: scale(1.05);
                filter: grayscale(0%);
            }

            .gallery-container:hover .gallery-panel:nth-child(1):not(:hover) .gallery-img {
                opacity: 0.4;
                filter: grayscale(80%);
            }

            .gallery-gradient {
                position: absolute;
                bottom: 0;
                left: 0;
                width: 100%;
                height: 70%;
                background: linear-gradient(to top, rgba(0, 0, 0, 0.95) 0%, rgba(0, 0, 0, 0) 100%);
                pointer-events: none;
            }

            .gallery-content {
                position: absolute;
                bottom: 0;
                left: 0;
                width: 100%;
                padding: 40px;
                color: white;
                box-sizing: border-box;
                display: flex;
                flex-direction: column;
                justify-content: flex-end;
                height: 100%;
            }

            .gallery-icon-wrap {
                width: 60px;
                height: 60px;
                background: rgba(255, 255, 255, 0.1);
                backdrop-filter: blur(10px);
                border-radius: 50%;
                display: flex;
                align-items: center;
                justify-content: center;
                font-size: 1.5rem;
                border: 1px solid rgba(255, 255, 255, 0.2);
                margin-bottom: 20px;
                transition: transform 0.5s ease, background 0.5s ease;
            }

            .gallery-panel:hover .gallery-icon-wrap,
            .gallery-panel:nth-child(1) .gallery-icon-wrap {
                background: var(--primary);
                transform: translateY(-10px);
                border-color: var(--primary);
            }

            .gallery-container:hover .gallery-panel:not(:hover) .gallery-icon-wrap {
                background: rgba(255, 255, 255, 0.1);
                transform: translateY(0);
                border-color: rgba(255, 255, 255, 0.2);
            }

            .gallery-title {
                font-size: 2.2rem;
                font-weight: 800;
                white-space: nowrap;
                margin-bottom: 0;
                transition: margin-bottom 0.5s ease;
                color: white;
            }

            .gallery-text {
                font-size: 1.1rem;
                line-height: 1.6;
                color: rgba(255, 255, 255, 0.9);
                max-height: 0;
                opacity: 0;
                overflow: hidden;
                transition: all 0.5s cubic-bezier(0.2, 0.8, 0.2, 1);
                max-width: 400px;
                white-space: normal;
            }

            .gallery-panel:hover .gallery-text,
            .gallery-panel:nth-child(1) .gallery-text {
                max-height: 200px;
                opacity: 1;
                margin-top: 15px;
            }

            .gallery-container:hover .gallery-panel:not(:hover) .gallery-text {
                max-height: 0;
                opacity: 0;
                margin-top: 0;
            }

            @media (max-width: 1024px) {
                .gallery-container {
                    flex-direction: column;
                    height: 120vh;
                    padding: 0 20px;
                }

                .gallery-panel {
                    flex: 1;
                }

                .gallery-panel:hover {
                    flex: 2;
                }

                .gallery-panel:nth-child(1) {
                    flex: 2;
                }

                .gallery-container:hover .gallery-panel:not(:hover) {
                    flex: 1;
                }

                .gallery-title {
                    white-space: normal;
                    font-size: 1.5rem;
                }

                .gallery-content {
                    padding: 20px;
                }
            }

            /* Professional Gravitational Pull System */
            .hub-section {
                background: transparent;
                color: var(--text-color);
                padding: 100px 50px;
                position: relative;
                overflow: hidden;
            }

            .hub-header {
                position: relative;
                z-index: 2;
                max-width: 1200px;
                margin: 0 auto;
                padding: 0 0 10px;
                text-align: center;
            }

            .integrations-pill {
                display: inline-block;
                padding: 8px 20px;
                border-radius: 999px;
                font-size: 11px;
                font-weight: 700;
                letter-spacing: 0.18em;
                margin-bottom: 24px;
                text-transform: uppercase;
                background:black;
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
                background-clip: text;
                border: 1px solid #8CB369;
            }

            .hub-header h2 {
                font-size: 56px;
                line-height: 1.1;
                font-weight: 800;
                margin-bottom: 20px;
                color: #8CB369;
                letter-spacing: -0.03em;
            }

            .hub-header h2 span {
                background: #8CB369;
                -webkit-background-clip: text;
                -webkit-text-fill-color: transparent;
                background-clip: text;
            }

            .hub-header p {
                font-size: 16px;
                line-height: 1.65;
                color: var(--text-gray-color);
                max-width: 620px;
                margin: 0 auto;
            }

            .hub-visualization {
                position: relative;
                max-width: 95%;
                height: 500px;
                margin: 0 auto;
                z-index: 1;
            }

            .hub-svg {
                position: absolute;
                inset: 0;
                width: 100%;
                height: 100%;
                z-index: 1;
                pointer-events: none;
            }

            /* Replace the existing .hub-line styles with these more visible green lines */

.hub-line {
    fill: none;
    stroke: #8CB369; /* Solid green color */
    stroke-width: 2.5; /* Increased from 1 to 2.5 for better visibility */
    stroke-linecap: round;
    opacity: 0.9; /* Increased opacity */
    stroke-dasharray: none; /* Remove dash effect if any */
    filter: drop-shadow(0 0 8px rgba(140, 179, 105, 0.5)); /* Add glow effect */
    transition: all 0.5s ease;
}

/* For different phases, keep them green but adjust opacity/width */
.hub-phase-pull .hub-line {
    stroke: #8CB369;
    stroke-width: 3;
    opacity: 1;
    filter: drop-shadow(0 0 10px rgba(140, 179, 105, 0.8));
}

.hub-phase-absorb .hub-line {
    stroke: #5B8C5A; /* Slightly darker green during absorb */
    stroke-width: 2;
    opacity: 0.8;
    filter: drop-shadow(0 0 12px rgba(140, 179, 105, 0.6));
}

.hub-phase-eject .hub-line {
    stroke: #8CB369;
    stroke-width: 4; /* Thicker during eject animation */
    opacity: 1;
    filter: drop-shadow(0 0 15px rgba(140, 179, 105, 0.9));
    transition: stroke-dashoffset 1.5s cubic-bezier(0.22, 1, 0.36, 1), 
                stroke 1.8s ease, 
                stroke-width 1.8s ease;
}

.hub-phase-cooldown .hub-line,
.hub-phase-idle .hub-line {
    stroke: #8CB369;
    stroke-width: 2.5;
    opacity: 0.8;
    filter: drop-shadow(0 0 8px rgba(140, 179, 105, 0.4));
}

            .hub-phase-cooldown .hub-line,
            .hub-phase-idle .hub-line {
                stroke: rgba(140, 179, 105, 0.4);
                stroke-width: 1;
            }

            .hub-center {
                position: absolute;
                top: 50%;
                left: 50%;
                width: 200px;
                height: 200px;
                transform: translate(-50%, -50%);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 10;
                pointer-events: none;
            }

            .hub-accretion {
                position: absolute;
                inset: 50%;
                width: 175px;
                height: 175px;
                border-radius: 50%;
                transform: translate(-50%, -50%) rotate(0deg);
                border: 1px solid transparent;
                border-top-color: rgba(140, 179, 105, 0);
                animation: orbit-idle 12s linear infinite;
                z-index: 2;
                transition: border-top-color 1.5s ease, border-right-color 1.5s ease, width 1.5s ease, height 1.5s ease, filter 1.5s ease;
            }

            .hub-phase-pull .hub-accretion {
                border-top-color: rgba(140, 179, 105, 0.35);
                border-right-color: rgba(91, 140, 90, 0.15);
                animation-duration: 6s;
                filter: drop-shadow(0 0 6px rgba(140, 179, 105, 0.3));
            }

            .hub-phase-absorb .hub-accretion {
                width: 160px;
                height: 160px;
                border-top-color: rgba(140, 179, 105, 0.65);
                border-right-color: rgba(91, 140, 90, 0.3);
                animation-duration: 2.5s;
                filter: drop-shadow(0 0 12px rgba(140, 179, 105, 0.5));
            }

            .hub-phase-eject .hub-accretion {
                width: 220px;
                height: 220px;
                border-top-color: rgba(140, 179, 105, 0.2);
                border-right-color: rgba(140, 179, 105, 0.08);
                animation-duration: 10s;
                filter: none;
                transition: width 0.8s ease, height 0.8s ease, border-top-color 0.5s ease;
            }

            .hub-phase-cooldown .hub-accretion,
            .hub-phase-idle .hub-accretion {
                border-top-color: rgba(140, 179, 105, 0);
                border-right-color: transparent;
            }

            @keyframes orbit-idle {
                from {
                    transform: translate(-50%, -50%) rotate(0deg);
                }

                to {
                    transform: translate(-50%, -50%) rotate(360deg);
                }
            }

            .hub-shockwave {
                position: absolute;
                inset: 50%;
                width: 160px;
                height: 160px;
                border-radius: 50%;
                border: 1px solid rgba(140, 179, 105, 0);
                transform: translate(-50%, -50%) scale(0.9);
                pointer-events: none;
                z-index: 4;
                opacity: 0;
            }

            .hub-phase-eject .hub-shockwave {
                animation: gravity-release 1.6s cubic-bezier(0.16, 1, 0.3, 1) forwards;
            }

            @keyframes gravity-release {
                0% {
                    transform: translate(-50%, -50%) scale(0.9);
                    border-color: rgba(140, 179, 105, 0.7);
                    opacity: 1;
                }

                60% {
                    border-color: rgba(140, 179, 105, 0.15);
                }

                100% {
                    transform: translate(-50%, -50%) scale(2.8);
                    border-color: rgba(140, 179, 105, 0);
                    opacity: 0;
                }
            }

            .hub-pulse {
                position: absolute;
                inset: 50%;
                width: 140px;
                height: 140px;
                border-radius: 50%;
                transform: translate(-50%, -50%);
                background: radial-gradient(circle, rgba(140, 179, 105, 0.12) 0%, rgba(140, 179, 105, 0.04) 50%, transparent 70%);
                filter: blur(8px);
                animation: ambient-pulse 6s ease-in-out infinite;
                z-index: 1;
                pointer-events: none;
            }

            .pulse-2 {
                animation-delay: 2s;
            }

            .pulse-3 {
                animation-delay: 4s;
            }

            .hub-phase-pull .hub-pulse,
            .hub-phase-absorb .hub-pulse {
                opacity: 0.3;
            }

            .hub-phase-eject .hub-pulse {
                opacity: 1;
                animation-duration: 2s;
            }

            @keyframes ambient-pulse {

                0%,
                100% {
                    transform: translate(-50%, -50%) scale(0.85);
                    opacity: 0.4;
                }

                50% {
                    transform: translate(-50%, -50%) scale(1.2);
                    opacity: 0.9;
                }
            }

            .hub-core {
                position: relative;
                width: 150px;
                height: 150px;
                background: var(--surface-color);
                border-radius: 60px;
                border: 1px solid rgba(255, 255, 255, 0.08);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 3;
                box-shadow: 0 0 30px rgba(140, 179, 105, 0.18), 0 0 60px rgba(140, 179, 105, 0.06);
                transition: box-shadow 1.5s ease, border-color 1.5s ease, transform 1.5s cubic-bezier(0.4, 0, 0.2, 1), background 1.5s ease;
                pointer-events: all;
            }

            .hub-phase-pull .hub-core {
                box-shadow: 0 0 40px rgba(140, 179, 105, 0.32), 0 0 80px rgba(140, 179, 105, 0.12), inset 0 0 20px rgba(140, 179, 105, 0.06);
                border-color: rgba(140, 179, 105, 0.22);
                transform: scale(1.04);
            }

            .hub-phase-absorb .hub-core {
                box-shadow: 0 0 0 2px rgba(140, 179, 105, 0.22), 0 0 50px rgba(140, 179, 105, 0.55), 0 0 120px rgba(91, 140, 90, 0.25), inset 0 0 20px rgba(140, 179, 105, 0.15);
                border-color: rgba(140, 179, 105, 0.5);
                transform: scale(1.08);
                background: var(--background-color);
                transition: box-shadow 0.5s ease, border-color 0.5s ease, transform 0.5s cubic-bezier(0.4, 0, 0.2, 1), background 0.5s ease;
            }

            .hub-phase-eject .hub-core {
                box-shadow: 0 0 50px rgba(140, 179, 105, 0.22), 0 0 100px rgba(140, 179, 105, 0.08);
                border-color: rgba(140, 179, 105, 0.18);
                transform: scale(0.98);
                background: var(--surface-color);
                transition: box-shadow 0.5s ease, border-color 0.5s ease, transform 0.5s cubic-bezier(0.4, 0, 0.6, 1), background 0.5s ease;
            }

            .hub-phase-cooldown .hub-core,
            .hub-phase-idle .hub-core {
                box-shadow: 0 0 30px rgba(140, 179, 105, 0.18), 0 0 60px rgba(140, 179, 105, 0.06);
                border-color: rgba(255, 255, 255, 0.08);
                transform: scale(1);
            }

            .hub-core:hover {
                border-color: rgba(140, 179, 105, 0.25);
                box-shadow: 0 0 40px rgba(140, 179, 105, 0.3), 0 0 80px rgba(140, 179, 105, 0.1);
                transform: scale(1.04);
            }

            .hub-center-logo {
                width: 100px;
                height: auto;
                transition: transform 1.5s ease, filter 1.5s ease, opacity 1.5s ease;
                object-fit: contain;
                /* filter: invert(1); */
            }

            .hub-phase-absorb .hub-center-logo {
                opacity: 0.7;
                filter: brightness(1.2) drop-shadow(0 0 8px rgba(140, 179, 105, 0.5));
                transition: transform 0.5s ease, filter 0.5s ease, opacity 0.5s ease;
            }

            .hub-phase-eject .hub-center-logo {
                opacity: 1;
                filter: brightness(1.1);
                transition: transform 0.5s ease, filter 0.5s ease, opacity 0.3s ease;
            }

            .hub-node {
                position: absolute;
                width: 70px;
                height: 70px;
                background: var(--surface-color);
                border-radius: 14px;
                border: 1px solid rgba(255, 255, 255, 0.07);
                display: flex;
                align-items: center;
                justify-content: center;
                z-index: 5;
                cursor: pointer;
                box-shadow: 0 8px 24px rgba(0, 0, 0, 0.35);
                --pull-x: 0px;
                --pull-y: 0px;
                transition: transform 2.0s cubic-bezier(0.25, 0.46, 0.45, 0.94), opacity 0.8s ease, border-color 0.8s ease, box-shadow 0.8s ease;
            }

            .hub-phase-idle .hub-node,
            .hub-phase-cooldown .hub-node {
                transform: translate(0, 0) scale(1);
                opacity: 1;
                border-color: rgba(255, 255, 255, 0.07);
                box-shadow: 0 8px 24px rgba(0, 0, 0, 0.35);
                transition: transform 2.2s cubic-bezier(0.25, 0.46, 0.45, 0.94), opacity 1s ease, border-color 1s ease, box-shadow 1s ease;
            }

            .hub-phase-pull .hub-node {
                transform: translate(var(--pull-x), var(--pull-y)) scale(0.88);
                opacity: 0.75;
                border-color: rgba(140, 179, 105, 0.22);
                box-shadow: 0 4px 12px rgba(0, 0, 0, 0.4), 0 0 16px rgba(140, 179, 105, 0.12);
                transition: transform 3.4s cubic-bezier(0.4, 0, 0.2, 1), opacity 3.4s cubic-bezier(0.4, 0, 0.2, 1), border-color 2s ease, box-shadow 2s ease;
            }

            .hub-phase-absorb .hub-node {
                transform: translate(var(--pull-x), var(--pull-y)) scale(0.1);
                opacity: 0;
                transition: transform 0.6s cubic-bezier(0.55, 0, 1, 0.45), opacity 0.5s ease;
            }

            .hub-phase-eject .hub-node {
                transform: translate(0, 0) scale(1.04);
                opacity: 1;
                border-color: rgba(140, 179, 105, 0.18);
                box-shadow: 0 8px 28px rgba(0, 0, 0, 0.4), 0 0 20px rgba(140, 179, 105, 0.1);
                transition: transform 1.4s cubic-bezier(0.22, 1, 0.36, 1), opacity 0.4s ease, border-color 0.6s ease, box-shadow 0.6s ease;
            }

            .left.l1 {
                left: 21%;
                top: 9%;
                --pull-x: 165px;
                --pull-y: 190px;
            }

            .left.l2 {
                left: 13%;
                top: 31%;
                --pull-x: 265px;
                --pull-y: 90px;
            }

            .left.l3 {
                left: 24%;
                top: 43%;
                --pull-x: 175px;
                --pull-y: 20px;
            }

            .left.l4 {
                left: 11%;
                top: 69%;
                --pull-x: 295px;
                --pull-y: -100px;
            }

            .right.r1 {
                right: 21%;
                top: 9%;
                --pull-x: -165px;
                --pull-y: 190px;
            }

            .right.r2 {
                right: 13%;
                top: 31%;
                --pull-x: -265px;
                --pull-y: 90px;
            }

            .right.r3 {
                right: 24%;
                top: 43%;
                --pull-x: -175px;
                --pull-y: 20px;
            }

            .right.r4 {
                right: 11%;
                top: 69%;
                --pull-x: -295px;
                --pull-y: -100px;
            }

            .hub-node:hover {
                transform: scale(1.1);
                border-color: rgba(140, 179, 105, 0.3);
                box-shadow: 0 12px 32px rgba(0, 0, 0, 0.5), 0 0 20px rgba(140, 179, 105, 0.14);
                z-index: 20;
            }

            .node-logo-icon {
                font-size: 28px;
                color: var(--text-color);
                transition: transform 0.3s ease, color 0.3s ease, filter 0.3s ease;
            }

            .hub-node:hover .node-logo-icon {
                transform: scale(1.08);
                color: #8CB369;
                filter: brightness(1.2);
            }

            @media (max-width: 1200px) {
                .hub-header h2 {
                    font-size: 48px;
                }

                .hub-visualization {
                    max-width: 1000px;
                    height: 450px;
                }

                .hub-center {
                    width: 130px;
                    height: 130px;
                }

                .hub-core {
                    width: 108px;
                    height: 108px;
                }

                .hub-center-logo {
                    width: 70px;
                    height: auto;
                }

                .hub-accretion {
                    width: 150px;
                    height: 150px;
                }

                .hub-pulse {
                    width: 120px;
                    height: 120px;
                }

                .hub-node {
                    width: 64px;
                    height: 64px;
                }

                .node-logo-icon {
                    font-size: 24px;
                }
            }

            @media (max-width: 1024px) {
                .hub-section {
                    padding: 100px 0 60px;
                }

                .hub-header {
                    padding: 0 24px;
                }

                .hub-header h2 {
                    font-size: 42px;
                }

                .hub-header p {
                    font-size: 15px;
                }

                .hub-visualization {
                    height: 420px;
                }

                .hub-center {
                    width: 120px;
                    height: 120px;
                }

                .hub-core {
                    width: 96px;
                    height: 96px;
                    border-radius: 18px;
                }

                .hub-center-logo {
                    width: 60px;
                    height: auto;
                }

                .hub-accretion {
                    width: 135px;
                    height: 135px;
                }

                .hub-pulse {
                    width: 110px;
                    height: 110px;
                }

                .hub-node {
                    width: 60px;
                    height: 60px;
                }

                .node-logo-icon {
                    font-size: 22px;
                }

                .left.l1 {
                    left: 16%;
                    --pull-x: 135px;
                    --pull-y: 160px;
                }

                .left.l2 {
                    left: 10%;
                    --pull-x: 210px;
                    --pull-y: 70px;
                }

                .left.l3 {
                    left: 19%;
                    --pull-x: 140px;
                    --pull-y: 16px;
                }

                .left.l4 {
                    left: 9%;
                    --pull-x: 225px;
                    --pull-y: -80px;
                }

                .right.r1 {
                    right: 16%;
                    --pull-x: -135px;
                    --pull-y: 160px;
                }

                .right.r2 {
                    right: 10%;
                    --pull-x: -210px;
                    --pull-y: 70px;
                }

                .right.r3 {
                    right: 19%;
                    --pull-x: -140px;
                    --pull-y: 16px;
                }

                .right.r4 {
                    right: 9%;
                    --pull-x: -225px;
                    --pull-y: -80px;
                }
            }

            @media (max-width: 768px) {
                .hub-section {
                    padding: 80px 0 50px;
                }

                .hub-header h2 {
                    font-size: 36px;
                }

                .hub-header p {
                    font-size: 15px;
                }

                .hub-visualization {
                    height: 360px;
                }

                .hub-center {
                    width: 110px;
                    height: 110px;
                }

                .hub-core {
                    width: 88px;
                    height: 88px;
                }

                .hub-center-logo {
                    width: 50px;
                    height: auto;
                }

                .hub-accretion {
                    width: 120px;
                    height: 120px;
                }

                .hub-pulse {
                    width: 100px;
                    height: 100px;
                }

                .hub-node {
                    width: 56px;
                    height: 56px;
                    border-radius: 12px;
                }

                .node-logo-icon {
                    font-size: 20px;
                }

                .left.l1 {
                    left: 12%;
                    --pull-x: 115px;
                    --pull-y: 130px;
                }

                .left.l2 {
                    left: 8%;
                    --pull-x: 175px;
                    --pull-y: 55px;
                }

                .left.l3 {
                    left: 14%;
                    --pull-x: 115px;
                    --pull-y: 12px;
                }

                .left.l4 {
                    left: 6%;
                    --pull-x: 185px;
                    --pull-y: -65px;
                }

                .right.r1 {
                    right: 12%;
                    --pull-x: -115px;
                    --pull-y: 130px;
                }

                .right.r2 {
                    right: 8%;
                    --pull-x: -175px;
                    --pull-y: 55px;
                }

                .right.r3 {
                    right: 14%;
                    --pull-x: -115px;
                    --pull-y: 12px;
                }

                .right.r4 {
                    right: 6%;
                    --pull-x: -185px;
                    --pull-y: -65px;
                }
            }

            @media (max-width: 640px) {
                .hub-header h2 {
                    font-size: 32px;
                }

                .integrations-pill {
                    font-size: 10px;
                    padding: 7px 16px;
                }

                .hub-visualization {
                    height: 300px;
                }

                .hub-center {
                    width: 96px;
                    height: 96px;
                }

                .hub-core {
                    width: 78px;
                    height: 78px;
                }

                .hub-center-logo {
                    width: 40px;
                    height: auto;
                }

                .hub-node {
                    width: 50px;
                    height: 50px;
                }

                .node-logo-icon {
                    font-size: 18px;
                }
            }

            @media (max-width: 480px) {
                .hub-section {
                    padding: 60px 0 40px;
                }

                .hub-header {
                    padding: 0 20px;
                }

                .hub-header h2 {
                    font-size: 28px;
                }

                .hub-header p {
                    font-size: 14px;
                }

                .hub-visualization {
                    height: 260px;
                }

                .hub-center {
                    width: 84px;
                    height: 84px;
                }

                .hub-core {
                    width: 68px;
                    height: 68px;
                    border-radius: 14px;
                }

                .hub-center-logo {
                    width: 35px;
                    height: auto;
                }

                .hub-accretion {
                    width: 95px;
                    height: 95px;
                }

                .hub-pulse {
                    width: 80px;
                    height: 80px;
                }

                .hub-node {
                    width: 44px;
                    height: 44px;
                    border-radius: 10px;
                }

                .node-logo-icon {
                    font-size: 16px;
                }

                .left.l1 {
                    left: 8%;
                    --pull-x: 85px;
                    --pull-y: 90px;
                }

                .left.l2 {
                    left: 5%;
                    --pull-x: 130px;
                    --pull-y: 40px;
                }

                .left.l3 {
                    left: 9%;
                    --pull-x: 85px;
                    --pull-y: 8px;
                }

                .left.l4 {
                    left: 4%;
                    --pull-x: 135px;
                    --pull-y: -48px;
                }

                .right.r1 {
                    right: 8%;
                    --pull-x: -85px;
                    --pull-y: 90px;
                }

                .right.r2 {
                    right: 5%;
                    --pull-x: -130px;
                    --pull-y: 40px;
                }

                .right.r3 {
                    right: 9%;
                    --pull-x: -85px;
                    --pull-y: 8px;
                }

                .right.r4 {
                    right: 4%;
                    --pull-x: -135px;
                    --pull-y: -48px;
                }
            }

            @media (max-width: 375px) {
                .hub-header h2 {
                    font-size: 26px;
                }

                .hub-visualization {
                    height: 230px;
                }

                .hub-core {
                    width: 60px;
                    height: 60px;
                }

                .hub-center-logo {
                    width: 30px;
                    height: auto;
                }

                .hub-node {
                    width: 40px;
                    height: 40px;
                }

                .node-logo-icon {
                    font-size: 14px;
                }
            }

            /* Elite CTA Card */
            .elite-cta-section {
                padding: 150px 0;
                background: var(--background-color);
                position: relative;
                overflow: hidden;
                z-index: 1;
            }

            .elite-cta-bg-glow {
                position: absolute;
                top: 50%;
                left: 50%;
                transform: translate(-50%, -50%) scale(1.5);
                width: 100%;
                height: 100%;
                background-color: var(--primary);
                border-radius: 50%;
                filter: blur(150px);
                opacity: 0.1;
                z-index: -1;
            }

            .elite-cta-card {
                background: rgba(255, 255, 255, 0.9);
                backdrop-filter: blur(20px);
                border: 1px solid rgba(255, 255, 255, 0.9);
                border-radius: 40px;
                padding: 80px;
                display: grid;
                grid-template-columns: 1.2fr 1fr;
                gap: 60px;
                position: relative;
                overflow: hidden;
                box-shadow: 0 20px 40px rgba(0, 0, 0, 0.05);
                transition: box-shadow 0.5s ease, transform 0.5s ease;
            }

            .elite-cta-card:hover {
                box-shadow: 0 30px 60px rgba(0, 0, 0, 0.1);
            }

            .elite-cta-card-corner {
                position: absolute;
                top: 0;
                right: 0;
                width: 250px;
                height: 250px;
                background-color: var(--primary);
                opacity: 0.05;
                border-bottom-left-radius: 100%;
                transition: transform 0.7s ease;
            }

            .elite-cta-card:hover .elite-cta-card-corner {
                transform: scale(1.5);
            }

            .elite-cta-content {
                position: relative;
                z-index: 10;
            }

            .elite-cta-form {
                display: flex;
                gap: 15px;
                margin-bottom: 20px;
            }

            @media (max-width: 768px) {
                .elite-cta-form {
                    flex-direction: column;
                }

                .elite-cta-card {
                    grid-template-columns: 1fr;
                    padding: 40px 20px;
                }
            }

            .elite-cta-card .form-control {
                border-radius: 16px;
                height: 65px;
                border: 2px solid #e2e8f0;
                font-size: 1.1rem;
                padding-left: 20px;
                transition: all 0.3s ease;
                box-shadow: 0 4px 6px rgba(0, 0, 0, 0.05);
                flex-grow: 1;
            }

            .elite-cta-card .form-control:focus {
                border-color: var(--primary);
                box-shadow: 0 0 0 4px rgba(140, 179, 105, 0.2);
                outline: none;
            }

            .elite-cta-card .btn-primary {
                height: 65px;
                padding: 0 45px;
                border-radius: 16px;
                font-weight: 700;
                font-size: 1.1rem;
                white-space: nowrap;
                display: flex;
                align-items: center;
                justify-content: center;
                gap: 12px;
                box-shadow: 0 10px 20px rgba(140, 179, 105, 0.3);
                border: none;
            }

            .cta-visual-floating {
                position: relative;
                display: inline-block;
                max-width: 400px;
                width: 100%;
                transition: transform 0.5s ease;
                z-index: 10;
            }

            .cta-visual-floating:hover {
                transform: scale(1.05);
            }

            .cta-visual-floating img {
                width: 100%;
                object-fit: cover;
                border-radius: 30px;
                box-shadow: 0 30px 60px rgba(0, 0, 0, 0.1);
            }

            .cta-floating-badge {
                position: absolute;
                bottom: -24px;
                left: -24px;
                background: white;
                padding: 16px;
                border-radius: 16px;
                box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
                border: 1px solid rgba(0, 0, 0, 0.05);
                display: flex;
                align-items: center;
                gap: 12px;
                animation: bounce-badge 3s ease-in-out infinite;
            }

            .cta-badge-icon {
                width: 48px;
                height: 48px;
                border-radius: 50%;
                background: rgba(140, 179, 105, 0.15);
                display: flex;
                align-items: center;
                justify-content: center;
                color: var(--primary);
                font-size: 1.25rem;
            }

            @keyframes bounce-badge {

                0%,
                100% {
                    transform: translateY(0);
                }

                50% {
                    transform: translateY(-15px);
                }
            }

            /* Advanced Footer */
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
            }

            .footer-bottom-elite {
                margin-top: 80px;
                padding-top: 40px;
                border-top: 1px solid rgba(255, 255, 255, 0.05);
                display: flex;
                justify-content: space-between;
                align-items: center;
            }

            /* Scroll Progress Bar */
            .scroll-progress {
                position: fixed;
                top: 0;
                left: 0;
                width: 0%;
                height: 4px;
                background: var(--primary);
                z-index: 1000;
            }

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
                color: var(--primary);
                opacity: 0;
                visibility: hidden;
                transition: all 0.8s cubic-bezier(0.68, -0.55, 0.265, 1.55);
                white-space: nowrap;
                text-shadow: 0 0 10px rgba(140, 179, 105, 0.3);
            }

            .rotating-text.active {
                opacity: 1;
                visibility: visible;
                transform: translateX(-50%) scale(1);
                animation: textGlow 2s ease-in-out infinite;
            }

            /* Animation for text change */
            @keyframes textGlow {

                0%,
                100% {
                    text-shadow: 0 0 10px rgba(140, 179, 105, 0.3);
                }

                50% {
                    text-shadow: 0 0 30px rgba(140, 179, 105, 0.7);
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
                background: linear-gradient(90deg, transparent, var(--primary), transparent);
                animation: indicatorPulse 2s ease-in-out infinite;
            }

            @keyframes indicatorPulse {

                0%,
                100% {
                    width: 30px;
                    opacity: 0.5;
                }

                50% {
                    width: 80px;
                    opacity: 1;
                }
            }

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
                background: linear-gradient(to right, var(--primary), #4a7c59);
                -webkit-background-clip: text;
                background-clip: text;
                color: transparent;
                font-family: 'Poppins', 'Inter', sans-serif;
            }

            .care-suite-hero-text p {
                font-size: 1.2rem;
                color: var(--text-gray-color);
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
                color: var(--primary);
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
                background-color: var(--primary);
                color: #FFFFFF;
                box-shadow: 0 4px 12px rgba(140, 179, 105, 0.3);
            }

            .care-suite-btn-primary:hover {
                background-color: var(--primary-hover);
                transform: translateY(-2px);
                box-shadow: 0 6px 16px rgba(140, 179, 105, 0.4);
            }

            .care-suite-btn-secondary {
                background-color: transparent;
                color: var(--primary);
                border: 2px solid var(--primary);
            }

            .care-suite-btn-secondary:hover {
                background-color: rgba(140, 179, 105, 0.08);
                transform: translateY(-2px);
            }

            .care-suite-btn-tertiary {
                background-color: #FFFFFF;
                color: var(--text-color);
                border: 1px solid var(--border-color);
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
                color: var(--primary);
                font-size: 1.3rem;
                font-weight: 700;
            }

            .care-suite-sidebar-toggle {
                background: none;
                border: none;
                color: var(--text-gray-color);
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
                color: var(--primary);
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
                color: var(--text-gray-color);
                font-weight: 500;
                position: relative;
            }

            .care-suite-sidebar.collapsed .care-suite-nav-item {
                padding: 12px 10px;
                justify-content: center;
            }

            .care-suite-nav-item:hover {
                background-color: rgba(140, 179, 105, 0.08);
                color: var(--primary);
            }

            .care-suite-nav-item.active {
                background-color: rgba(140, 179, 105, 0.12);
                color: var(--primary);
                border-left-color: var(--primary);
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
                color: var(--text-gray-color);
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
                color: var(--text-color);
                font-weight: 600;
            }

            .care-suite-dashboard-controls {
                display: flex;
                gap: 12px;
                align-items: center;
            }

            .care-suite-date-display {
                color: var(--text-gray-color);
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
                border-color: var(--primary);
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
                border-color: var(--primary);
            }

            .care-suite-widget-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
                margin-bottom: 16px;
            }

            .care-suite-widget-title {
                font-weight: 600;
                color: var(--text-color);
            }

            .care-suite-widget-actions {
                display: flex;
                gap: 8px;
            }

            .care-suite-widget-action-btn {
                background: none;
                border: none;
                color: var(--text-gray-color);
                cursor: pointer;
                padding: 4px;
                border-radius: 4px;
                transition: all 0.2s ease;
            }

            .care-suite-widget-action-btn:hover {
                background-color: rgba(0, 0, 0, 0.05);
                color: var(--primary);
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
                background-color: var(--primary);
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
                color: var(--text-color);
                margin-bottom: 8px;
            }

            .care-suite-widget-change {
                font-size: 0.9rem;
                color: var(--text-gray-color);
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
                color: var(--text-gray-color);
                transition: all 0.2s ease;
            }

            .care-suite-calendar-nav button:hover {
                background-color: rgba(140, 179, 105, 0.08);
                color: var(--primary);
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
                background-color: var(--primary);
                color: #FFFFFF;
            }

            .care-suite-calendar-day.today {
                background-color: rgba(140, 179, 105, 0.2);
                color: var(--primary);
                font-weight: 600;
            }

            .care-suite-calendar-day.has-appointment::after {
                content: '';
                position: absolute;
                bottom: 4px;
                width: 4px;
                height: 4px;
                background-color: var(--primary);
                border-radius: 50%;
            }

            .care-suite-calendar-day.other-month {
                color: var(--text-gray-color);
                opacity: 0.6;
            }

            .care-suite-calendar-day-name {
                height: 36px;
                display: flex;
                align-items: center;
                justify-content: center;
                font-weight: 600;
                color: var(--text-gray-color);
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
                color: var(--text-color);
            }

            .care-suite-appointment-patient {
                color: var(--text-gray-color);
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
                color: var(--text-color);
            }

            .care-suite-mobile-icons {
                display: flex;
                gap: 4px;
                color: var(--text-color);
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
                color: var(--text-color);
            }

            .care-suite-mobile-stat-label {
                font-size: 0.8rem;
                color: var(--text-gray-color);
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
                color: var(--text-gray-color);
                font-size: 0.8rem;
                cursor: pointer;
                transition: all 0.2s ease;
            }

            .care-suite-mobile-nav-item.active {
                color: var(--primary);
            }

            .care-suite-mobile-nav-item:hover {
                color: var(--primary);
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
                from {
                    opacity: 0;
                }

                to {
                    opacity: 1;
                }
            }

            @keyframes float {

                0%,
                100% {
                    transform: translateY(0);
                }

                50% {
                    transform: translateY(-15px);
                }
            }

            @keyframes spin {
                0% {
                    transform: rotate(0deg);
                }

                100% {
                    transform: rotate(360deg);
                }
            }

            @keyframes fadeOut {
                from {
                    opacity: 1;
                    transform: translateY(0);
                }

                to {
                    opacity: 0;
                    transform: translateY(-10px);
                }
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
                    border-bottom-color: var(--primary);
                }
            }

            /* Responsive adjustments for rotating text */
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
    </head>

    <body class="light-mode">
        <!-- Dark Mode Toggle -->
        

        <!-- Modern Header with Navigation -->
        <header class="modern-header">
            <!-- Main Navigation -->
            <nav class="compact-nav">
                <div class="container">
                    <!-- Logo Section -->
                    <div class="logo d-flex align-items-center">
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo"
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
                            <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="CareSuite Logo"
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
                <svg class="heartbeat-line" viewBox="0 0 1200 200" preserveAspectRatio="none"
                    style="opacity: 0.3; filter: blur(3px); transform: translateY(-20px);">
                    <path class="heartbeat-path"
                        d="M0,100 L300,100 L330,30 L360,170 L390,100 L450,100 L480,30 L510,170 L540,100 L600,100 L630,30 L660,170 L690,100 L750,100 L780,30 L810,170 L840,100 L1200,100" />
                </svg>
                <!-- Tertiary heartbeat line -->
                <svg class="heartbeat-line" viewBox="0 0 1200 200" preserveAspectRatio="none"
                    style="opacity: 0.3; filter: blur(3px); transform: translateY(20px);">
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
                            <span class="rotating-text" data-text="Healthcare Professionals">Healthcare
                                Professionals</span>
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
                <img src="uploads/doctos11.png" class="doctor-group-img" alt="Medical Team"
                    onerror="this.src='https://placehold.co/1000x600/transparent/8CB369?text=Doctor+Group+Image'">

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
                        style="position:absolute; bottom:-10px; right:-10px; font-size:1.2rem; color:var(--primary); animation: iconPulse 2s infinite;"></i>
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

        <script>
            // Rotating Text Animation
            document.addEventListener('DOMContentLoaded', function () {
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
                                        <input type="text" class="care-suite-search-box"
                                            placeholder="Search patients..." id="careSuiteSearchBox">
                                        <button class="care-suite-btn care-suite-btn-tertiary"
                                            id="careSuiteNotificationsBtn">
                                            <i class="fas fa-bell"></i>
                                            <span class="care-suite-notification-badge">5</span>
                                        </button>
                                        <div class="care-suite-date-display" id="careSuiteCurrentDate">Monday, October
                                            23, 2023</div>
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
                                        <button class="care-suite-btn care-suite-btn-tertiary"
                                            id="careSuiteAddAppointmentBtn">
                                            <i class="fas fa-plus"></i> Add Appointment
                                        </button>
                                    </div>
                                    <div class="care-suite-appointments-container" id="careSuiteAppointmentsContainer">
                                    </div>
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
                                            <div class="care-suite-mobile-stat-value" id="careSuiteMobilePatientsCount">
                                                1,247</div>
                                            <div class="care-suite-mobile-stat-label">Active Patients</div>
                                        </div>
                                        <i class="fas fa-user-injured" style="color: #8CB369;"></i>
                                    </div>
                                    <div class="care-suite-mobile-stat">
                                        <div>
                                            <div class="care-suite-mobile-stat-value"
                                                id="careSuiteMobileAppointmentsCount">18</div>
                                            <div class="care-suite-mobile-stat-label">Today's Appointments</div>
                                        </div>
                                        <i class="fas fa-calendar-check" style="color: #A37CC9;"></i>
                                    </div>
                                    <div class="care-suite-mobile-stat">
                                        <div>
                                            <div class="care-suite-mobile-stat-value"
                                                id="careSuiteMobilePrescriptionsCount">328</div>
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

        <!-- Rolling Ticker Section -->
        <div class="elite-ticker">
            <div class="ticker-wrap">
                <span class="ticker-item">Next-Gen Healthcare</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Real-Time Sync</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">AI Diagnostics</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Global Standards</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Patient First</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Next-Gen Healthcare</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Real-Time Sync</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">AI Diagnostics</span>
                <span class="ticker-item">★</span>
                <span class="ticker-item">Global Standards</span>
            </div>
        </div>

        <section class="hub-section">
            <div class="hub-header">
                <span class="integrations-pill">Unified Integrations</span>
                <h2>
                    One platform <span>Every system <br />connected</span>
                </h2>
                <p>
                    CareSuite connects your cloud, operations, security, and enterprise
                    tools into a single intelligent command layer.
                </p>
            </div>

            <div class="hub-visualization hub-phase-idle" id="hubVisualization">
                <svg class="hub-svg" viewBox="0 0 1600 600" preserveAspectRatio="xMidYMid meet">
                    <!-- LEFT -->
                    <path d="M150 -100 C 450 220, 600 240, 800 300" class="hub-line" />
                    <path d="M150 10 C 450 240, 600 255, 800 300" class="hub-line" />
                    <path d="M150 100 C 450 260, 600 270, 800 300" class="hub-line" />
                    <path d="M150 200 C 450 280, 600 285, 800 300" class="hub-line" />
                    <path d="M150 300 C 450 300, 600 300, 800 300" class="hub-line" />
                    <path d="M150 400 C 450 320, 600 315, 800 300" class="hub-line" />
                    <path d="M150 500 C 450 340, 600 330, 800 300" class="hub-line" />
                    <path d="M220 550 C 450 360, 600 350, 800 300" class="hub-line" />
                    <!-- RIGHT -->
                    <path d="M1450 -100 C 1150 220, 1000 240, 800 300" class="hub-line" />
                    <path d="M1450 10 C 1150 240, 1000 255, 800 300" class="hub-line" />
                    <path d="M1450 100 C 1150 260, 1000 270, 800 300" class="hub-line" />
                    <path d="M1450 200 C 1150 280, 1000 285, 800 300" class="hub-line" />
                    <path d="M1450 300 C 1150 300, 1000 300, 800 300" class="hub-line" />
                    <path d="M1450 400 C 1150 320, 1000 315, 800 300" class="hub-line" />
                    <path d="M1450 500 C 1150 340, 1000 330, 800 300" class="hub-line" />
                    <path d="M1365 550 C 1150 360, 1000 350, 800 300" class="hub-line" />
                </svg>

                <div class="hub-center">
                    <span class="hub-accretion"></span>
                    <span class="hub-shockwave"></span>
                    <span class="hub-grav grav-1"></span>
                    <span class="hub-grav grav-2"></span>
                    <span class="hub-grav grav-3"></span>
                    <span class="hub-pulse pulse-1"></span>
                    <span class="hub-pulse pulse-2"></span>
                    <span class="hub-pulse pulse-3"></span>
                    <div class="hub-core">
                        <img src="<%= request.getContextPath() %>/uploads/caresuite_logo.png" alt="Devopstrio"
                            class="hub-center-logo" />
                    </div>
                </div>

                <div class="hub-node left l1"><i class="fas fa-pills node-logo-icon"></i></div>
                <div class="hub-node left l2"><i class="fas fa-flask node-logo-icon"></i></div>
                <div class="hub-node left l3"><i class="fas fa-user-md node-logo-icon"></i></div>
                <div class="hub-node left l4"><i class="fas fa-file-invoice-dollar node-logo-icon"></i></div>
                <div class="hub-node right r1"><i class="fas fa-ambulance node-logo-icon"></i></div>
                <div class="hub-node right r2"><i class="fas fa-calendar-check node-logo-icon"></i></div>
                <div class="hub-node right r3"><i class="fas fa-heartbeat node-logo-icon"></i></div>
                <div class="hub-node right r4"><i class="fas fa-x-ray node-logo-icon"></i></div>
            </div>
        </section>
        </section>
        <!-- Elite Workflow: 3D Tile Interactions -->
        <section class="elite-workflow">
            <div class="container">
                <div class="text-center mb-10">
                    <h2 class="display-3 font-bold text-primary mb-4">A Dynamic Workflow Ecosystem</h2>
                    <p class="text-muted text-xl max-w-2xl mx-auto">Hover over the cards to explore the 3D depth and
                        interactive details of our system nodes.</p>
                </div>
                <div class="workflow-cards-container">
                    <div class="elite-workflow-card" id="workflowNode1">
                        <div class="mb-6"><i class="fas fa-microchip text-4xl text-primary"></i></div>
                        <h3 class="text-2xl font-bold mb-4">Neural Data Entry</h3>
                        <p class="text-muted">Predictive field completion and voice-to-text integration reduces clinical
                            note-taking time by 60%.</p>
                    </div>
                    <div class="elite-workflow-card" id="workflowNode2">
                        <div class="mb-6"><i class="fas fa-network-wired text-4xl text-primary"></i></div>
                        <h3 class="text-2xl font-bold mb-4">Fluid Interop</h3>
                        <p class="text-muted">Universal HL7/FHIR compatibility ensuring your patient data flows securely
                            across all local and global hospital networks.</p>
                    </div>
                    <div class="elite-workflow-card" id="workflowNode3">
                        <div class="mb-6"><i class="fas fa-infinity text-4xl text-primary"></i></div>
                        <h3 class="text-2xl font-bold mb-4">Chrono-Timeline</h3>
                        <p class="text-muted">A beautiful, scrollable timeline of patient history that visualizes vitals
                            and medications over years in seconds.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- Expert Interactive Gallery Section -->
        <section class="expert-interactive-gallery">
            <div class="container mb-5">
                <div class="text-center">
                    <span class="text-dark font-bold uppercase tracking-widest mb-4 d-block"
                        style="letter-spacing: 2px;">Elite Architecture</span>
                    <h2 class="display-3 font-black text-primary mb-4">Why Top Hospitals Choose CareSuite</h2>
                    <p class="text-gray-600 text-xl max-w-2xl mb-4 ">Hover across the architectural pillars below to
                        explore our dynamic, military-grade integrated ecosystem.</p>
                </div>
            </div>

            <div class="gallery-container">
                <!-- Panel 1 -->
                <div class="gallery-panel">
                    <img src="https://images.unsplash.com/photo-1519494026892-80bbd2d6fd0d?w=1000&q=80"
                        alt="Reliability" class="gallery-img">
                    <div class="gallery-gradient"></div>
                    <div class="gallery-content">
                        <div class="gallery-icon-wrap"><i class="fas fa-server"></i></div>
                        <h3 class="gallery-title">99.9% Cloud Uptime</h3>
                        <p class="gallery-text">Built on decentralized, resilient cloud network topology. Designed to
                            ensure your hospital operates flawlessly, without a second of downtime.</p>
                    </div>
                </div>

                <!-- Panel 2 -->
                <div class="gallery-panel">
                    <img src="https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=1000&q=80" alt="Security"
                        class="gallery-img">
                    <div class="gallery-gradient"></div>
                    <div class="gallery-content">
                        <div class="gallery-icon-wrap"><i class="fas fa-shield-alt"></i></div>
                        <h3 class="gallery-title">Military-Grade Security</h3>
                        <p class="gallery-text">End-to-end multi-state encryption. Strictly HIPAA compliant with
                            automated intrusion detection running seamlessly in the background.</p>
                    </div>
                </div>

                <!-- Panel 3 -->
                <div class="gallery-panel">
                    <img src="uploads/sl3.jpg" alt="Analytics" class="gallery-img">
                    <div class="gallery-gradient"></div>
                    <div class="gallery-content">
                        <div class="gallery-icon-wrap"><i class="fas fa-brain"></i></div>
                        <h3 class="gallery-title">AI Predictive Analytics</h3>
                        <p class="gallery-text">Analyze deep clinical data streams dynamically. Our AI models predict
                            patient admission spikes and resource depletion autonomously.</p>
                    </div>
                </div>

                <!-- Panel 4 -->
                <div class="gallery-panel">
                    <img src="uploads/sl4.jfif" alt="Integration" class="gallery-img">
                    <div class="gallery-gradient"></div>
                    <div class="gallery-content">
                        <div class="gallery-icon-wrap"><i class="fas fa-network-wired"></i></div>
                        <h3 class="gallery-title">Global FHIR Integration</h3>
                        <p class="gallery-text">Flawless interoperability across networks. Instantly query and ingest
                            patient history from global institutions natively within CareSuite.</p>
                    </div>
                </div>
            </div>
        </section>

        <!-- Integrated Platform Section: Revolving Ecosystem -->


        <!-- Elite CTA -->
        <section class="elite-cta-section">
            <div class="elite-cta-bg-glow"></div>
            <div class="container">
                <div class="elite-cta-card">
                    <div class="elite-cta-card-corner"></div>

                    <div class="elite-cta-content">
                        <span class="text-primary font-bold uppercase tracking-widest mb-4 d-block"
                            style="letter-spacing: 2px;">Take the Leap</span>
                        <h2 class="display-4 font-black mb-6 text-dark" style="line-height: 1.1;">Ready to Elevate Your
                            Institution?</h2>
                        <p class="text-xl text-muted mb-8 leading-relaxed">Join 500+ elite clinics and hospitals
                            worldwide who have completely transformed their patient experience and operational
                            efficiency with CareSuite.</p>

                        <form class="elite-cta-form" onsubmit="event.preventDefault();">
                            <input type="email" placeholder="Enter your hospital email address..." class="form-control"
                                required>
                            <button class="btn-primary">
                                Get Started <i class="fas fa-arrow-right"></i>
                            </button>
                        </form>
                        <p class="text-sm text-muted font-medium"><i class="fas fa-lock me-2" style="opacity: 0.5;"></i>
                            No credit card required. Cancel anytime.</p>
                    </div>

                    <div class="text-center position-relative"
                        style="display: flex; align-items: center; justify-content: center;">
                        <div class="cta-visual-floating">
                            <img src="uploads/ac.png" alt="Medical Professional">

                            <!-- CTA Floating elements -->
                            <div class="cta-floating-badge">
                                <div class="cta-badge-icon">
                                    <i class="fas fa-check"></i>
                                </div>
                                <div style="text-align: left;">
                                    <div class="font-bold text-dark" style="line-height: 1.2;">System Ready</div>
                                    <div class="text-muted" style="font-size: 0.8rem;">Deploy in 48 hours</div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- Elite Footer -->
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
                <p class="text-muted text-lg mb-8" style="max-width: 300px;">Redefining the digital heartbeat of modern medical institutions through unified intelligence.</p>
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
                    <li class="mb-3"><a href="index.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Home</a></li>
                    <li class="mb-3"><a href="features.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Features</a></li>
                    <li class="mb-3"><a href="pricing.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Pricing</a></li>
                    <li class="mb-3"><a href="About_us.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>About Us</a></li>
                    <li class="mb-3"><a href="Contact_us.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Contact</a></li>
                </ul>
            </div>

            <!-- Platform -->
            <div>
                <h4 class="text-white font-bold mb-6">Platform</h4>
                <ul class="footer-links">
                    <li class="mb-3"><a href="EMR.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>EMR Engine</a></li>
                    <li class="mb-3"><a href="Lab.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Lab Connect</a></li>
                    <li class="mb-3"><a href="Pharmacy_connect.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Pharmacy Management</a></li>
                    <li class="mb-3"><a href="Analytics.jsp" class="text-reset"><i class="fas fa-chevron-right me-2" style="font-size: 0.7rem;"></i>Analytics & Reports</a></li>
                </ul>
            </div>

            <!-- Legal & Policies -->
            <div>
                <h4 class="text-white font-bold mb-6">Legal & Policies</h4>
                <ul class="footer-links">
                    <li class="mb-3"><a href="privacy-policy.jsp" class="text-reset"><i class="fas fa-shield-alt me-2"></i>Privacy Policy</a></li>
                    <li class="mb-3"><a href="terms-of-use.jsp" class="text-reset"><i class="fas fa-file-contract me-2"></i>Terms of Use</a></li>
                    <li class="mb-3"><a href="disclaimer.jsp" class="text-reset"><i class="fas fa-exclamation-triangle me-2"></i>Disclaimer</a></li>
                    <li class="mb-3"><a href="cookie-policy.jsp" class="text-reset"><i class="fas fa-cookie-bite me-2"></i>Cookie Policy</a></li>
                    <li class="mb-3"><a href="hipaa-compliance.jsp" class="text-reset"><i class="fas fa-lock me-2"></i>HIPAA Compliance</a></li>
                </ul>
            </div>
        </div>

        <!-- Newsletter Section -->
        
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

<!-- Add this CSS to your existing styles -->
<style>
    .footer-links {
        list-style: none;
        padding: 0;
        margin: 0;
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
    
    .newsletter-form .form-control:focus {
        border-color: var(--primary);
        box-shadow: 0 0 0 2px rgba(140, 179, 105, 0.2);
        outline: none;
    }
    
    .footer-bottom-elite {
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 20px;
    }
    
    .footer-bottom-links a {
        color: #94a3b8;
        text-decoration: none;
        transition: color 0.3s ease;
        font-size: 0.9rem;
    }
    
    .footer-bottom-links a:hover {
        color: var(--primary);
    }
    
    @media (max-width: 768px) {
        .footer-bottom-elite {
            flex-direction: column;
            text-align: center;
        }
        
        .newsletter-form {
            flex-direction: column;
        }
        
        .footer-grid-elite {
            gap: 30px;
        }
    }
</style>

        <!-- Scroll Progress -->
        <div class="scroll-progress"></div>

        <script>
            gsap.registerPlugin(ScrollTrigger);

            document.addEventListener('DOMContentLoaded', function () {
                // Initialize Header Effects
                initHeader();

                // Initialize Theme
                initTheme();

                // Initialize Advanced Animations
                initEliteAnimations();
            });

            function initHeader() {
                const compactNav = document.querySelector('.compact-nav');
                const mobileMenuBtn = document.getElementById('mobileMenuBtn');
                const mobileMenuOverlay = document.getElementById('mobileMenuOverlay');
                const mobileMenuClose = document.getElementById('mobileMenuClose');

                window.addEventListener('scroll', () => {
                    if (window.scrollY > 50) {
                        compactNav.classList.add('scrolled');
                    } else {
                        compactNav.classList.remove('scrolled');
                    }
                });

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

            function initTheme() {
                const darkModeToggle = document.getElementById('darkModeToggle');
                const darkModeIcon = document.getElementById('darkModeIcon');
                const body = document.body;

                const toggle = () => {
                    if (body.classList.contains('light-mode')) {
                        body.classList.replace('light-mode', 'dark-mode');
                        darkModeIcon.textContent = 'light_mode';
                        localStorage.setItem('theme', 'dark');
                    } else {
                        body.classList.replace('dark-mode', 'light-mode');
                        darkModeIcon.textContent = 'dark_mode';
                        localStorage.setItem('theme', 'light');
                    }
                };

                darkModeToggle.addEventListener('click', toggle);

                if (localStorage.getItem('theme') === 'dark') {
                    body.classList.replace('light-mode', 'dark-mode');
                    darkModeIcon.textContent = 'light_mode';
                }
            }

            function initEliteAnimations() {
                // 2. Scroll Progress Bar
                gsap.to(".scroll-progress", {
                    width: "100%",
                    ease: "none",
                    scrollTrigger: {
                        trigger: "body",
                        start: "top top",
                        end: "bottom bottom",
                        scrub: 0.3
                    }
                });

                // 3. Workflow Card 3D Tilt
                const cards = document.querySelectorAll(".elite-workflow-card");
                cards.forEach(card => {
                    card.addEventListener("mousemove", (e) => {
                        const rect = card.getBoundingClientRect();
                        const x = e.clientX - rect.left;
                        const y = e.clientY - rect.top;
                        const centerX = rect.width / 2;
                        const centerY = rect.height / 2;
                        const rotateX = (y - centerY) / 10;
                        const rotateY = (centerX - x) / 10;

                        gsap.to(card, {
                            rotateX: rotateX,
                            rotateY: rotateY,
                            scale: 1.05,
                            duration: 0.5,
                            ease: "power2.out"
                        });
                    });

                    card.addEventListener("mouseleave", () => {
                        gsap.to(card, {
                            rotateX: 0,
                            rotateY: 0,
                            scale: 1,
                            duration: 0.5,
                            ease: "power2.out"
                        });
                    });
                });

                // 4.b Interactive Revolving Platform (Updated Gravity Pull System)
                const PULL_DURATION = 3400;
                const ABSORB_DURATION = 600;
                const EJECT_DURATION = 1400;
                const COOLDOWN_DURATION = 2800;

                const hubVisualization = document.getElementById("hubVisualization");
                let timerRef = null;

                if (hubVisualization) {
                    const setPhase = (phase) => {
                        hubVisualization.className = `hub-visualization hub-phase-${phase}`;
                    };

                    const startCycle = () => {
                        setPhase("pull");
                        timerRef = setTimeout(() => {
                            setPhase("absorb");
                            timerRef = setTimeout(() => {
                                setPhase("eject");
                                timerRef = setTimeout(() => {
                                    setPhase("cooldown");
                                    timerRef = setTimeout(() => {
                                        setPhase("idle");
                                        timerRef = setTimeout(() => startCycle(), 600);
                                    }, COOLDOWN_DURATION);
                                }, EJECT_DURATION);
                            }, ABSORB_DURATION);
                        }, PULL_DURATION);
                    };

                    const firstDelay = setTimeout(() => startCycle(), 1200);
                }

                // 5. Section Heading Entrance Reveal
                gsap.utils.toArray("h2").forEach(heading => {
                    gsap.from(heading, {
                        opacity: 0,
                        y: 50,
                        duration: 1,
                        scrollTrigger: {
                            trigger: heading,
                            start: "top 90%",
                            toggleActions: "play none none reverse"
                        }
                    });
                });
            }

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
            document.addEventListener('DOMContentLoaded', function () {
                // Initialize current date
                const currentDate = new Date();
                updateDateDisplay(currentDate);
                updateMobileTime();

                // Sidebar toggle functionality
                const sidebar = document.getElementById('careSuiteSidebar');
                const sidebarToggle = document.getElementById('careSuiteSidebarToggle');

                if (sidebarToggle) {
                    sidebarToggle.addEventListener('click', function () {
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
                    item.addEventListener('click', function () {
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
                    widget.addEventListener('click', function (e) {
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
                    prevMonthBtn.addEventListener('click', function () {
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
                    nextMonthBtn.addEventListener('click', function () {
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
                    todayBtn.addEventListener('click', function () {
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
                    addAppointmentBtn.addEventListener('click', function () {
                        showNotification('Creating new appointment (Demo feature)');
                    });
                }

                // Search box
                const searchBox = document.getElementById('careSuiteSearchBox');
                if (searchBox) {
                    searchBox.addEventListener('input', function () {
                        if (this.value.length > 2) {
                            showNotification('Searching for: ' + this.value);
                        }
                    });
                }

                // Notifications button
                const notificationsBtn = document.getElementById('careSuiteNotificationsBtn');
                if (notificationsBtn) {
                    notificationsBtn.addEventListener('click', function () {
                        showNotification('You have 5 unread notifications');
                    });
                }

                // Mobile navigation
                const mobileNavItems = document.querySelectorAll('.care-suite-mobile-nav-item');
                mobileNavItems.forEach(item => {
                    item.addEventListener('click', function () {
                        mobileNavItems.forEach(i => i.classList.remove('active'));
                        this.classList.add('active');
                        const section = this.getAttribute('data-mobile-section');
                        showNotification(`Mobile: Switched to ${section} view`);
                    });
                });

                // Get Started button
                const getStartedBtn = document.getElementById('getStartedBtn');
                if (getStartedBtn) {
                    getStartedBtn.addEventListener('click', function () {
                        showNotification('Starting your free trial... Redirecting to signup page.');
                    });
                }

                // Request Demo button
                const requestDemoBtn = document.getElementById('requestDemoBtn');
                if (requestDemoBtn) {
                    requestDemoBtn.addEventListener('click', function () {
                        showNotification('Demo request form would open here.');
                    });
                }

                // View Features button
                const viewFeaturesBtn = document.getElementById('viewFeaturesBtn');
                if (viewFeaturesBtn) {
                    viewFeaturesBtn.addEventListener('click', function () {
                        showNotification('Viewing all platform features...');
                    });
                }

                // Dashboard callout close
                const calloutClose = document.getElementById('calloutClose');
                const dashboardCallout = document.querySelector('.dashboard-callout');

                if (calloutClose && dashboardCallout) {
                    calloutClose.addEventListener('click', function () {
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

                        dayElement.addEventListener('click', function () {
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

                        item.addEventListener('click', function () {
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
                    background-color: var(--primary);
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

    
    <script>
        document.addEventListener('DOMContentLoaded', () => {
            const hub = document.getElementById('hubVisualization');
            if (!hub) return;
            
            // Cycle through phases
            const phases = ['hub-phase-idle', 'hub-phase-pull', 'hub-phase-absorb', 'hub-phase-eject'];
            let currentPhase = 0;
            
            setInterval(() => {
                // Remove old classes, add new
                hub.className = 'hub-visualization ' + phases[currentPhase];
                
                // Enhance lines with stroke-dasharray to make them come from the center
                const lines = hub.querySelectorAll('.hub-line');
                lines.forEach((line) => {
                    const length = line.getTotalLength();
                    if (!line.hasAttribute('data-length')) {
                        line.setAttribute('data-length', length);
                        line.style.strokeDasharray = length;
                        line.style.strokeDashoffset = length; // start hidden
                    }
                    
                    if (phases[currentPhase] === 'hub-phase-eject') {
                        line.style.transition = 'stroke-dashoffset 1.5s cubic-bezier(0.22, 1, 0.36, 1), stroke 1.8s ease, stroke-width 1.8s ease';
                        line.style.strokeDashoffset = '0'; // Grow from center outwards
                    } else if (phases[currentPhase] === 'hub-phase-absorb') {
                        line.style.transition = 'stroke-dashoffset 0.8s cubic-bezier(0.55, 0, 1, 0.45)';
                        line.style.strokeDashoffset = length; // Pull back into center
                    }
                });
                
                // Nodes also pop out from center slightly
                const nodes = hub.querySelectorAll('.hub-node');
                if (phases[currentPhase] === 'hub-phase-eject') {
                    nodes.forEach(node => {
                        node.style.boxShadow = '0 0 30px rgba(140, 179, 105, 0.6)';
                        setTimeout(() => node.style.boxShadow = '', 1000);
                    });
                }
                
                currentPhase = (currentPhase + 1) % phases.length;
            }, 3500);
        });
    </script>
</body>

    </html>