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

        /* Utility Classes */
        .text-center {
            text-align: center;
        }

        .flex {
            display: flex;
        }

        .flex-col {
            flex-direction: column;
        }

        .items-center {
            align-items: center;
        }

        .justify-between {
            justify-content: space-between;
        }

        .justify-center {
            justify-content: center;
        }

        .grid {
            display: grid;
        }

        .hidden {
            display: none;
        }

        .relative {
            position: relative;
        }

        .absolute {
            position: absolute;
        }

        .sticky {
            position: sticky;
        }

        .overflow-hidden {
            overflow: hidden;
        }

        .rounded {
            border-radius: 0.5rem;
        }

        .rounded-lg {
            border-radius: 0.75rem;
        }

        .rounded-xl {
            border-radius: 1rem;
        }

        .rounded-2xl {
            border-radius: 1.25rem;
        }

        .rounded-3xl {
            border-radius: 1.5rem;
        }

        .rounded-full {
            border-radius: 9999px;
        }

        .shadow {
            box-shadow: 0 4px 6px -1px var(--shadow-color);
        }

        .shadow-lg {
            box-shadow: 0 10px 15px -3px var(--shadow-color);
        }

        .shadow-xl {
            box-shadow: 0 20px 25px -5px var(--shadow-color);
        }

        .shadow-2xl {
            box-shadow: 0 25px 50px -12px var(--shadow-color);
        }

        .border {
            border: 1px solid var(--border-color);
        }

        .border-b {
            border-bottom: 1px solid var(--border-color);
        }

        .border-t {
            border-top: 1px solid var(--border-color);
        }

        .w-full {
            width: 100%;
        }

        .h-full {
            height: 100%;
        }

        .h-auto {
            height: auto;
        }

        .object-cover {
            object-fit: cover;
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

        .gap-6 {
            gap: 1.5rem;
        }

        .gap-8 {
            gap: 2rem;
        }

        .space-y-2 > * + * {
            margin-top: 0.5rem;
        }

        .space-y-3 > * + * {
            margin-top: 0.75rem;
        }

        .space-y-4 > * + * {
            margin-top: 1rem;
        }

        .space-y-6 > * + * {
            margin-top: 1.5rem;
        }

        .space-y-8 > * + * {
            margin-top: 2rem;
        }

        .mb-2 {
            margin-bottom: 0.5rem;
        }

        .mb-4 {
            margin-bottom: 1rem;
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

        .mb-16 {
            margin-bottom: 4rem;
        }

        .mt-8 {
            margin-top: 2rem;
        }

        .mt-12 {
            margin-top: 3rem;
        }

        .mt-20 {
            margin-top: 5rem;
        }

        .py-3 {
            padding-top: 0.75rem;
            padding-bottom: 0.75rem;
        }

        .py-4 {
            padding-top: 1rem;
            padding-bottom: 1rem;
        }

        .py-6 {
            padding-top: 1.5rem;
            padding-bottom: 1.5rem;
        }

        .py-8 {
            padding-top: 2rem;
            padding-bottom: 2rem;
        }

        .py-12 {
            padding-top: 3rem;
            padding-bottom: 3rem;
        }

        .py-16 {
            padding-top: 4rem;
            padding-bottom: 4rem;
        }

        .py-20 {
            padding-top: 5rem;
            padding-bottom: 5rem;
        }

        .px-3 {
            padding-left: 0.75rem;
            padding-right: 0.75rem;
        }

        .px-4 {
            padding-left: 1rem;
            padding-right: 1rem;
        }

        .px-6 {
            padding-left: 1.5rem;
            padding-right: 1.5rem;
        }

        .px-8 {
            padding-left: 2rem;
            padding-right: 2rem;
        }

        .p-4 {
            padding: 1rem;
        }

        .p-6 {
            padding: 1.5rem;
        }

        .p-8 {
            padding: 2rem;
        }

        .text-xs {
            font-size: 0.75rem;
        }

        .text-sm {
            font-size: 0.875rem;
        }

        .text-base {
            font-size: 1rem;
        }

        .text-lg {
            font-size: 1.125rem;
        }

        .text-xl {
            font-size: 1.25rem;
        }

        .text-2xl {
            font-size: 1.5rem;
        }

        .text-3xl {
            font-size: 1.875rem;
        }

        .text-4xl {
            font-size: 2.25rem;
        }

        .text-6xl {
            font-size: 3.75rem;
        }

        .font-light {
            font-weight: 300;
        }

        .font-normal {
            font-weight: 400;
        }

        .font-medium {
            font-weight: 500;
        }

        .font-semibold {
            font-weight: 600;
        }

        .font-bold {
            font-weight: 700;
        }

        .font-extrabold {
            font-weight: 800;
        }

        .uppercase {
            text-transform: uppercase;
        }

        .leading-tight {
            line-height: 1.25;
        }

        .leading-relaxed {
            line-height: 1.625;
        }

        .tracking-wide {
            letter-spacing: 0.025em;
        }

        .tracking-wider {
            letter-spacing: 0.05em;
        }

        .tracking-widest {
            letter-spacing: 0.1em;
        }

        .opacity-60 {
            opacity: 0.6;
        }

        .opacity-80 {
            opacity: 0.8;
        }

        .opacity-90 {
            opacity: 0.9;
        }

        .grayscale {
            filter: grayscale(100%);
        }

        .backdrop-blur-sm {
            backdrop-filter: blur(4px);
        }

        .line-clamp-3 {
            display: -webkit-box;
            -webkit-line-clamp: 3;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }

        .z-10 {
            z-index: 10;
        }

        .z-20 {
            z-index: 20;
        }

        .z-30 {
            z-index: 30;
        }

        .z-50 {
            z-index: 50;
        }

        /* Animations */
        @keyframes fadeIn {
            from { opacity: 0; }
            to { opacity: 1; }
        }

        @keyframes fadeInUp {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes fadeInLeft {
            from {
                opacity: 0;
                transform: translateX(-20px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        @keyframes fadeInRight {
            from {
                opacity: 0;
                transform: translateX(20px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        @keyframes float {
            0%, 100% { transform: translateY(0); }
            50% { transform: translateY(-10px); }
        }

        @keyframes pulse-glow {
            0%, 100% { box-shadow: 0 0 10px rgba(140, 179, 105, 0.5); }
            50% { box-shadow: 0 0 20px rgba(140, 179, 105, 0.8); }
        }

        @keyframes slideInFromLeft {
            from { transform: translateX(-100%); }
            to { transform: translateX(0); }
        }

        .animate-fade-in {
            animation: fadeIn 0.8s ease-out;
        }

        .animate-fade-in-up {
            animation: fadeInUp 0.8s ease-out;
        }

        .animate-fade-in-left {
            animation: fadeInLeft 0.8s ease-out;
        }

        .animate-fade-in-right {
            animation: fadeInRight 0.8s ease-out;
        }

        .animate-float {
            animation: float 3s ease-in-out infinite;
        }

        .animate-pulse-glow {
            animation: pulse-glow 2s ease-in-out infinite;
        }

        .animate-slide-in-left {
            animation: slideInFromLeft 0.8s ease-out;
        }

        /* Transition Classes */
        .transition-all {
            transition: all var(--transition-speed) ease;
        }
        /* Modern Header CSS */
.modern-header {
    position: sticky;
    top: 0;
    z-index: 1000;
    background: var(--background-color);
    box-shadow: 0 2px 20px rgba(0, 0, 0, 0.08);
    transition: all 0.3s ease;
}
#hero-vanta {
    position: relative;
    min-height: 100vh;
    overflow: hidden;
}

#hero-vanta canvas {
    position: absolute;
    inset: 0;
    z-index: 0;
}

#hero-vanta > * {
    position: relative;
    z-index: 2;
}


.dark-mode .modern-header {
    background: rgba(17, 24, 39, 0.95);
    backdrop-filter: blur(10px);
    box-shadow: 0 2px 20px rgba(0, 0, 0, 0.2);
}

/* Announcement Bar */
.announcement-bar {
    background: linear-gradient(90deg, var(--primary) 0%, var(--primary-hover) 100%);
    color: white;
    padding: 8px 0;
    font-size: 0.75rem;
    font-weight: 500;
}

.announcement-bar .container {
    display: flex;
    align-items: center;
    justify-content: space-between;
    max-width: 1280px;
    margin: 0 auto;
    padding: 0 1rem;
}

.announcement-text {
    display: flex;
    align-items: center;
    gap: 6px;
}

.announcement-close {
    background: none;
    border: none;
    color: white;
    cursor: pointer;
    padding: 2px;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    transition: background 0.2s;
}

.announcement-close:hover {
    background: rgba(255, 255, 255, 0.1);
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

.logo-primary {\
    font-weight: 700;
    font-size: 1.2rem;
    color: #0d6efd;
}

.logo-secondary {
    font-weight: 700;
    font-size: 1.2rem;
    color: #198754;
    margin-left: 2px; /* optional spacing */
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
    gap: 24px;
}

@media (min-width: 1024px) {
    .desktop-nav {
        display: flex;
    }
}

.nav-links {
    display: flex;
    gap: 4px;
}

.nav-link {
    display: flex;
    align-items: center;
    gap: 6px;
    padding: 8px 16px;
    font-size: 0.875rem;
    font-weight: 500;
    color: var(--text-gray-color);
    border-radius: 8px;
    transition: all 0.2s ease;
    text-decoration: none;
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
    font-size: 1.125rem;
}

/* Navigation Actions */
.nav-actions {
    display: flex;
    align-items: center;
    gap: 12px;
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
    

    <!-- Navigation -->
    <!-- Modern Header with Navigation -->
<header class="modern-header">
    <!-- Top Announcement Bar -->
    

    <!-- Main Navigation -->
    <nav class="compact-nav">
        <div class="container">
            <!-- Logo Section -->
            <div class="logo d-flex align-items-center">
    <img src="<%= request.getContextPath() %>/uploads/test1.png"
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
                    <a href="About_us.jsp" class="nav-link">
                        <span class="material-icons-outlined">groups</span>
                        About
                    </a>
                    <a href="Contact_us.jsp" class="nav-link">
                        <span class="material-icons-outlined">contact_support</span>
                        Contact
                    </a>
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

    <!-- Hero Section -->
    <section class="hero" id="hero-vanta">
    <div class="container text-center">
        <h1 class="hero-title animate-fade-in-up">
            Healthcare. Connected. In Real Time.
        </h1>
        <p class="hero-subtitle animate-fade-in-up">
            One intelligent appointment flow that connects patients, receptionists, nurses, and doctors without confusion or delay.
        </p>
        <div class="hero-buttons animate-fade-in-up">
            <a href="signup.jsp" class="btn-primary">Get Started</a>
            <a href="login.jsp" class="btn-secondary">Sign In</a>
        </div>
        <div class="hero-image">
            <img src="uploads/Hero_1.png" alt="Group of diverse medical professionals smiling">
        </div>
    </div>
    <div class="diagonal-band animate-slide-in-left"></div>
</section>
<!-- CareSuite Hero Section - Standalone Component -->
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
                                <div class="care-suite-widget-change positive">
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
    <section class="trusted-section">
        <div class="container text-center">
            <p class="trusted-title">Trusted By</p>
            <p class="trusted-subtitle">Leading Organizations Worldwide</p>
            <div class="trusted-logos">
                <div class="flex items-center gap-2 font-bold text-xl dark:text-white"><span style="color: #3b82f6;">N</span> NCPL</div>
                <div class="flex items-center gap-2 font-bold text-xl dark:text-white border p-1 border-gray-400 dark:border-gray-600">VDCapital</div>
                <div class="flex items-center gap-2 font-bold text-xl dark:text-white bg-gray-800 text-white px-2 py-1 text-sm">SQUARESPACE</div>
                <div class="flex items-center gap-2 font-bold text-xl dark:text-white"><span class="material-icons-outlined">terrain</span> Tophat</div>
                <div class="flex items-center gap-2 font-bold text-xl dark:text-white"><span class="material-icons-outlined">check_circle</span> GoDaddy</div>
                <div class="flex items-center gap-2 font-bold text-xl text-red-500"><span class="material-icons-outlined">grid_view</span> SMU Health</div>
            </div>
        </div>
    </section>

    <!-- Roles Section -->
    <!-- Modern 3D Radial Roles Section -->
<section class="radial-roles-section">
    <div class="container">
        <h2 class="section-title">Healthcare Team <span class="gradient-text">Reimagined</span></h2>
        
        <div class="radial-container">
            <!-- Center Orb -->
            <div class="center-orb">
                <div class="orb-content">
                    <span class="material-icons-outlined">groups</span>
                    <span>Care Team</span>
                </div>
                <div class="pulse-ring"></div>
            </div>

            <!-- Radial Cards -->
            <div class="radial-card" style="--angle: 0deg; --delay: 0s;">
                <div class="card-3d">
                    <div class="card-face front">
                        <div class="card-media">
                            <img src="https://images.unsplash.com/photo-1582750433449-648ed127bb54?auto=format&fit=crop&w=400&q=80" alt="Receptionist">
                            <div class="media-overlay"></div>
                        </div>
                        <div class="card-info">
                            <h3>Receptionist</h3>
                            <p>The First Smile</p>
                        </div>
                    </div>
                    <div class="card-face back">
                        <h4>Key Responsibilities</h4>
                        <ul>
                            <li>Appointment Scheduling</li>
                            <li>Patient Check-in</li>
                            <li>Insurance Verification</li>
                        </ul>
                        <a href="#" class="card-link">View Details →</a>
                    </div>
                </div>
            </div>

            <div class="radial-card" style="--angle: 72deg; --delay: 0.2s;">
                <div class="card-3d">
                    <div class="card-face front">
                        <div class="card-media">
                            <img src="https://images.unsplash.com/photo-1551601651-2a8555f1a136?auto=format&fit=crop&w=400&q=80" alt="Nurse">
                            <div class="media-overlay"></div>
                        </div>
                        <div class="card-info">
                            <h3>Nurse</h3>
                            <p>The Compassion</p>
                        </div>
                    </div>
                    <div class="card-face back">
                        <h4>Key Responsibilities</h4>
                        <ul>
                            <li>Vital Signs</li>
                            <li>Patient Care</li>
                            <li>Medication Admin</li>
                        </ul>
                        <a href="#" class="card-link">View Details →</a>
                    </div>
                </div>
            </div>

            <div class="radial-card" style="--angle: 144deg; --delay: 0.4s;">
                <div class="card-3d">
                    <div class="card-face front">
                        <div class="card-media">
                            <img src="https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?auto=format&fit=crop&w=400&q=80" alt="Doctor">
                            <div class="media-overlay"></div>
                        </div>
                        <div class="card-info">
                            <h3>Doctor</h3>
                            <p>The Expertise</p>
                        </div>
                    </div>
                    <div class="card-face back">
                        <h4>Key Responsibilities</h4>
                        <ul>
                            <li>Diagnosis</li>
                            <li>Treatment Plans</li>
                            <li>Prescriptions</li>
                        </ul>
                        <a href="#" class="card-link">View Details →</a>
                    </div>
                </div>
            </div>

            <div class="radial-card" style="--angle: 216deg; --delay: 0.6s;">
                <div class="card-3d">
                    <div class="card-face front">
                        <div class="card-media">
                            <img src="https://images.unsplash.com/photo-1579154204601-01588f410e2f?auto=format&fit=crop&w=400&q=80" alt="Lab Tech">
                            <div class="media-overlay"></div>
                        </div>
                        <div class="card-info">
                            <h3>Lab Tech</h3>
                            <p>The Analyst</p>
                        </div>
                    </div>
                    <div class="card-face back">
                        <h4>Key Responsibilities</h4>
                        <ul>
                            <li>Sample Analysis</li>
                            <li>Test Results</li>
                            <li>Quality Control</li>
                        </ul>
                        <a href="#" class="card-link">View Details →</a>
                    </div>
                </div>
            </div>

            <div class="radial-card" style="--angle: 288deg; --delay: 0.8s;">
                <div class="card-3d">
                    <div class="card-face front">
                        <div class="card-media">
                            <img src="https://images.unsplash.com/photo-1587854692152-cbe660dbde88?auto=format&fit=crop&w=400&q=80" alt="Pharmacist">
                            <div class="media-overlay"></div>
                        </div>
                        <div class="card-info">
                            <h3>Pharmacist</h3>
                            <p>The Guardian</p>
                        </div>
                    </div>
                    <div class="card-face back">
                        <h4>Key Responsibilities</h4>
                        <ul>
                            <li>Dispensing</li>
                            <li>Drug Interactions</li>
                            <li>Patient Counseling</li>
                        </ul>
                        <a href="#" class="card-link">View Details →</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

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
                    <div class="flex gap-4">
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
            showNotification(`Switched to ${sectionNames[section]} view`);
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



    
</body>
</html>