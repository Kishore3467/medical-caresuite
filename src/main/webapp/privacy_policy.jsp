<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Privacy Policy | CareSuite - Healthcare Connected</title>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&amp;family=Poppins:wght@400;500;600;700&amp;display=swap" rel="stylesheet">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons+Outlined" rel="stylesheet">
    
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

        .animate-fade-in {
            animation: fadeIn 0.8s ease-out;
        }

        .animate-fade-in-up {
            animation: fadeInUp 0.8s ease-out;
        }

        /* Transition Classes */
        .transition-all {
            transition: all var(--transition-speed) ease;
        }
        .transition-colors {
            transition: color var(--transition-speed) ease, background-color var(--transition-speed) ease, border-color var(--transition-speed) ease;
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

        /* Privacy Policy Content Styles */
        .privacy-hero {
            padding: 8rem 0 4rem;
            text-align: center;
            background: linear-gradient(135deg, rgba(140, 179, 105, 0.1) 0%, transparent 100%);
        }

        .privacy-hero h1 {
            font-size: 3.5rem;
            margin-bottom: 1rem;
            background: linear-gradient(90deg, var(--primary), var(--primary-hover));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .privacy-hero p {
            font-size: 1.25rem;
            color: var(--text-gray-color);
            max-width: 800px;
            margin: 0 auto;
        }

        .privacy-content {
            padding: 4rem 0;
        }

        .privacy-container {
            max-width: 900px;
            margin: 0 auto;
        }

        .privacy-section {
            margin-bottom: 3rem;
            padding: 2rem;
            background: var(--surface-color);
            border-radius: 1rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }

        .privacy-section:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px -5px var(--shadow-color);
        }

        .privacy-section h2 {
            font-size: 1.75rem;
            margin-bottom: 1.5rem;
            color: var(--primary);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .privacy-section h3 {
            font-size: 1.25rem;
            margin: 1.5rem 0 0.75rem;
            color: var(--text-color);
        }

        .privacy-section p {
            margin-bottom: 1rem;
            color: var(--text-gray-color);
            line-height: 1.8;
        }

        .privacy-section ul {
            margin: 1rem 0 1.5rem 1.5rem;
            list-style: disc;
        }

        .privacy-section li {
            margin-bottom: 0.5rem;
            color: var(--text-gray-color);
            line-height: 1.6;
        }

        .privacy-section strong {
            color: var(--text-color);
            font-weight: 600;
        }

        .privacy-highlight {
            background: linear-gradient(120deg, rgba(140, 179, 105, 0.1) 0%, rgba(91, 140, 90, 0.1) 100%);
            border-left: 4px solid var(--primary);
            padding: 1.5rem;
            margin: 2rem 0;
            border-radius: 0.5rem;
        }

        .privacy-highlight p {
            margin: 0;
            color: var(--text-color);
            font-weight: 500;
        }

        .info-box {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
            padding: 1.5rem;
            background: rgba(140, 179, 105, 0.05);
            border-radius: 0.75rem;
            margin: 1.5rem 0;
        }

        .info-icon {
            color: var(--primary);
            font-size: 1.5rem;
            flex-shrink: 0;
        }

        .info-content h4 {
            margin-bottom: 0.5rem;
            color: var(--text-color);
        }

        .info-content p {
            margin: 0;
        }

        .last-updated {
            text-align: center;
            padding: 2rem;
            color: var(--text-gray-color);
            font-size: 0.875rem;
            border-top: 1px solid var(--border-color);
            margin-top: 4rem;
        }

        .contact-support {
            text-align: center;
            padding: 3rem;
            background: var(--surface-color);
            border-radius: 1rem;
            margin: 4rem 0;
        }

        .contact-support h3 {
            margin-bottom: 1rem;
            color: var(--text-color);
        }

        .contact-support p {
            margin-bottom: 1.5rem;
            color: var(--text-gray-color);
        }

        .btn-contact {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: var(--primary);
            color: white;
            padding: 0.75rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .btn-contact:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(140, 179, 105, 0.3);
        }

        /* Back to Top Button */
        .back-to-top {
            position: fixed;
            bottom: 2rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            background: var(--primary);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            z-index: 100;
            transition: all 0.3s ease;
            opacity: 0;
            visibility: hidden;
        }

        .back-to-top.visible {
            opacity: 1;
            visibility: visible;
        }

        .back-to-top:hover {
            transform: translateY(-3px);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.3);
        }

        /* Dark Mode Toggle */
        .dark-mode-toggle {
            position: fixed;
            bottom: 5rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--primary);
            color: white;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            z-index: 100;
            transition: all 0.3s ease;
        }

        .dark-mode-toggle:hover {
            transform: scale(1.1);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.3);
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

        /* Responsive Design */
        @media (max-width: 768px) {
            .privacy-hero {
                padding: 6rem 0 3rem;
            }

            .privacy-hero h1 {
                font-size: 2.5rem;
            }

            .privacy-hero p {
                font-size: 1.1rem;
                padding: 0 1rem;
            }

            .privacy-section {
                padding: 1.5rem;
            }

            .privacy-section h2 {
                font-size: 1.5rem;
            }

            .privacy-section h3 {
                font-size: 1.1rem;
            }
        }
    </style>
</head>
<body class="light-mode">
    <!-- Dark Mode Toggle -->
    <div class="dark-mode-toggle" id="darkModeToggle">
        <span class="material-icons-outlined" id="darkModeIcon">dark_mode</span>
    </div>

    <!-- Back to Top Button -->
    <div class="back-to-top" id="backToTop">
        <span class="material-icons-outlined">arrow_upward</span>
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
                        <a href="index.jsp" class="nav-link">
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
                    <a href="index.jsp" class="mobile-nav-link">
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

    <!-- Privacy Policy Hero Section -->
    <section class="privacy-hero">
        <div class="container">
            <h1 class="animate-fade-in-up">Privacy Policy</h1>
            <p class="animate-fade-in-up" style="animation-delay: 0.2s">
                Your privacy is our priority. Learn how we protect and manage your health information.
            </p>
            <div class="info-box animate-fade-in-up" style="animation-delay: 0.4s; max-width: 800px; margin: 2rem auto;">
                <span class="material-icons-outlined info-icon">verified</span>
                <div class="info-content">
                    <h4>HIPAA Compliant & Secure</h4>
                    <p>CareSuite is designed with healthcare-grade security and complies with HIPAA regulations to ensure your health information is protected.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Privacy Policy Content -->
    <section class="privacy-content">
        <div class="container privacy-container">
            <!-- Introduction -->
            <div class="privacy-section animate-fade-in-up">
                <h2>
                    <span class="material-icons-outlined">security</span>
                    Introduction & Scope
                </h2>
                <p>
                    Welcome to CareSuite. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our healthcare management platform. We are committed to protecting your privacy and handling your health information with the utmost care and confidentiality.
                </p>
                <p>
                    This policy applies to all users of CareSuite services, including patients, healthcare providers, administrative staff, and visitors to our website. By using our services, you consent to the practices described in this policy.
                </p>
            </div>

            <!-- Information We Collect -->
            <div class="privacy-section animate-fade-in-up" style="animation-delay: 0.1s">
                <h2>
                    <span class="material-icons-outlined">collect</span>
                    Information We Collect
                </h2>
                <p>We collect various types of information to provide and improve our services:</p>
                
                <h3>1. Personal Information</h3>
                <ul>
                    <li><strong>Identification Information:</strong> Name, date of birth, gender, contact details</li>
                    <li><strong>Contact Information:</strong> Email address, phone number, mailing address</li>
                    <li><strong>Account Information:</strong> Username, password, security questions</li>
                </ul>

                <h3>2. Health Information (Protected Health Information - PHI)</h3>
                <ul>
                    <li><strong>Medical History:</strong> Past illnesses, surgeries, medications</li>
                    <li><strong>Appointment Data:</strong> Visit dates, doctor notes, prescriptions</li>
                    <li><strong>Clinical Data:</strong> Vitals, lab results, diagnoses</li>
                    <li><strong>Insurance Information:</strong> Insurance provider, policy numbers</li>
                </ul>

                <h3>3. Technical Information</h3>
                <ul>
                    <li><strong>Device Information:</strong> IP address, browser type, operating system</li>
                    <li><strong>Usage Data:</strong> Pages visited, features used, time spent</li>
                    <li><strong>Location Data:</strong> General location for service optimization</li>
                </ul>

                <div class="privacy-highlight">
                    <p><strong>Important:</strong> We only collect health information that is necessary for providing healthcare services and with your explicit consent.</p>
                </div>
            </div>

            <!-- How We Use Information -->
            <div class="privacy-section animate-fade-in-up" style="animation-delay: 0.2s">
                <h2>
                    <span class="material-icons-outlined">manage_accounts</span>
                    How We Use Your Information
                </h2>
                <p>We use your information for the following purposes:</p>
                
                <h3>Primary Uses</h3>
                <ul>
                    <li>To provide and manage healthcare services</li>
                    <li>To facilitate communication between patients and healthcare providers</li>
                    <li>To schedule and manage appointments</li>
                    <li>To maintain accurate medical records</li>
                    <li>To process billing and insurance claims</li>
                </ul>

                <h3>Service Improvement</h3>
                <ul>
                    <li>To enhance and personalize user experience</li>
                    <li>To develop new features and services</li>
                    <li>To conduct research and analytics (anonymized data)</li>
                    <li>To ensure platform security and prevent fraud</li>
                </ul>

                <h3>Legal Compliance</h3>
                <ul>
                    <li>To comply with legal obligations and regulations</li>
                    <li>To respond to lawful requests from authorities</li>
                    <li>To protect our rights, privacy, safety, or property</li>
                </ul>
            </div>

            <!-- Information Sharing -->
            <div class="privacy-section animate-fade-in-up" style="animation-delay: 0.3s">
                <h2>
                    <span class="material-icons-outlined">share</span>
                    Information Sharing & Disclosure
                </h2>
                <p>We do not sell your personal or health information. We may share information in the following circumstances:</p>
                
                <h3>With Healthcare Providers</h3>
                <p>Your health information is shared with authorized healthcare providers involved in your care, as permitted by law and your consent.</p>

                <h3>With Your Consent</h3>
                <p>We share information when you give us explicit permission, such as sharing records with family members or other healthcare facilities.</p>

                <h3>For Legal Reasons</h3>
                <p>We may disclose information when required by law, court order, or government request.</p>

                <h3>With Service Providers</h3>
                <p>We work with trusted third-party service providers who assist in operating our platform. These providers are bound by strict confidentiality agreements.</p>

                <div class="privacy-highlight">
                    <p><strong>Business Associates:</strong> All third-party service providers who handle PHI are considered Business Associates under HIPAA and must sign Business Associate Agreements (BAAs) to ensure compliance.</p>
                </div>
            </div>

            <!-- Data Security -->
            <div class="privacy-section animate-fade-in-up" style="animation-delay: 0.4s">
                <h2>
                    <span class="material-icons-outlined">shield</span>
                    Data Security Measures
                </h2>
                <p>We implement comprehensive security measures to protect your information:</p>
                
                <h3>Technical Safeguards</h3>
                <ul>
                    <li>End-to-end encryption for all sensitive data</li>
                    <li>Secure socket layer (SSL) technology</li>
                    <li>Regular security audits and penetration testing</li>
                    <li>Multi-factor authentication for all accounts</li>
                    <li>Automatic session timeouts</li>
                </ul>

                <h3>Administrative Safeguards</h3>
                <ul>
                    <li>Strict access controls and role-based permissions</li>
                    <li>Regular staff training on privacy and security</li>
                    <li>Comprehensive privacy policies and procedures</li>
                    <li>Incident response and breach notification plans</li>
                </ul>

                <h3>Physical Safeguards</h3>
                <ul>
                    <li>Secure data centers with 24/7 monitoring</li>
                    <li>Biometric access controls</li>
                    <li>Redundant power and network systems</li>
                </ul>

                <div class="info-box">
                    <span class="material-icons-outlined info-icon">health_and_safety</span>
                    <div class="info-content">
                        <h4>HIPAA Compliance</h4>
                        <p>CareSuite is fully compliant with the Health Insurance Portability and Accountability Act (HIPAA) regulations. We maintain all required safeguards for Protected Health Information (PHI).</p>
                    </div>
                </div>
            </div>

            <!-- Your Rights -->
            <div class="privacy-section animate-fade-in-up" style="animation-delay: 0.5s">
                <h2>
                    <span class="material-icons-outlined">gavel</span>
                    Your Privacy Rights
                </h2>
                <p>You have the following rights regarding your information:</p>
                
                <h3>Access and Correction</h3>
                <ul>
                    <li><strong>Right to Access:</strong> Request copies of your health records</li>
                    <li><strong>Right to Correct:</strong> Request corrections to inaccurate information</li>
                    <li><strong>Right to Accounting:</strong> Receive a list of disclosures of your PHI</li>
                </ul>

                <h3>Control and Restrictions</h3>
                <ul>
                    <li><strong>Right to Restrict:</strong> Request restrictions on certain uses and disclosures</li>
                    <li><strong>Right to Confidential Communication:</strong> Request confidential communications</li>
                    <li><strong>Right to Opt-Out:</strong> Opt out of certain non-essential communications</li>
                </ul>

                <h3>Deletion and Portability</h3>
                <ul>
                    <li><strong>Right to Delete:</strong> Request deletion of certain information (subject to legal requirements)</li>
                    <li><strong>Right to Portability:</strong> Request transfer of your data to another provider</li>
                </ul>

                <p>To exercise any of these rights, please contact our Privacy Officer using the contact information below.</p>
            </div>

            <!-- Contact Support Section -->
            <div class="contact-support animate-fade-in-up" style="animation-delay: 0.6s">
                <h3>Questions About Our Privacy Policy?</h3>
                <p>If you have any questions or concerns about our privacy practices, or if you wish to exercise your privacy rights, please contact our Privacy Officer.</p>
                <a href="Contact_us.jsp" class="btn-contact">
                    <span class="material-icons-outlined">contact_support</span>
                    Contact Privacy Officer
                </a>
            </div>

            <!-- Last Updated -->
            <div class="last-updated animate-fade-in-up" style="animation-delay: 0.7s">
                <p><strong>Last Updated:</strong> December 1, 2023</p>
                <p>We may update this Privacy Policy periodically. We will notify you of any material changes by posting the new policy on our website and updating the "Last Updated" date.</p>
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
                        <li><a href="features.jsp" class="footer-link">Features</a></li>
                        <li><a href="features.jsp#functions" class="footer-link">Core Functions</a></li>
                        <li><a href="features.jsp#workflow" class="footer-link">Workflow</a></li>
                    </ul>
                </div>
                <div>
                    <h4 class="footer-col-title">Company</h4>
                    <ul class="footer-links">
                        <li><a href="About_us.jsp" class="footer-link">About Us</a></li>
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
                        <li><a href="privacy_policy.jsp" class="footer-link">Privacy Policy</a></li>
                        <li><a href="terms_of_service.jsp" class="footer-link">Terms of Service</a></li>
                        <li><a href="#" class="footer-link">HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>
            <div class="footer-divider">
                © 2023 CareSuite. All rights reserved.
            </div>
        </div>
    </footer>

    <!-- JavaScript -->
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
                
                // Show/hide back to top button
                const backToTop = document.getElementById('backToTop');
                if (window.scrollY > 300) {
                    backToTop.classList.add('visible');
                } else {
                    backToTop.classList.remove('visible');
                }
            });
            
            // Active link highlighting
            const currentPage = window.location.pathname.split('/').pop();
            const navLinks = document.querySelectorAll('.nav-link, .mobile-nav-link');
            
            navLinks.forEach(link => {
                link.classList.remove('active');
                
                if (link.getAttribute('href') === currentPage || 
                    (currentPage === 'privacy_policy.jsp' && link.textContent.includes('Privacy'))) {
                    link.classList.add('active');
                }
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

        // Back to Top Functionality
        const backToTop = document.getElementById('backToTop');
        backToTop.addEventListener('click', () => {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            });
        });

        // Privacy sections animation on scroll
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
        
        // Observe privacy sections
        document.querySelectorAll('.privacy-section, .contact-support, .last-updated').forEach(el => {
            observer.observe(el);
        });

        // Smooth scrolling for anchor links
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', function (e) {
                e.preventDefault();
                const targetId = this.getAttribute('href');
                if (targetId === '#') return;
                
                const targetElement = document.querySelector(targetId);
                if (targetElement) {
                    targetElement.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                    });
                }
            });
        });

        // Add hover effect to privacy sections
        const privacySections = document.querySelectorAll('.privacy-section');
        privacySections.forEach(section => {
            section.addEventListener('mouseenter', () => {
                section.style.transform = 'translateY(-5px)';
            });
            
            section.addEventListener('mouseleave', () => {
                section.style.transform = 'translateY(0)';
            });
        });
    </script>
</body>
</html>