<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HIPAA Compliance | CareSuite - Healthcare Connected</title>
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
            --hipaa-blue: #3B82F6;
            --hipaa-green: #10B981;
            --hipaa-red: #EF4444;
            --hipaa-yellow: #F59E0B;
            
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

        ul, ol {
            list-style-position: inside;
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

        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.5; }
        }

        @keyframes slideInLeft {
            from {
                opacity: 0;
                transform: translateX(-20px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        @keyframes slideInRight {
            from {
                opacity: 0;
                transform: translateX(20px);
            }
            to {
                opacity: 1;
                transform: translateX(0);
            }
        }

        .animate-fade-in {
            animation: fadeIn 0.8s ease-out;
        }

        .animate-fade-in-up {
            animation: fadeInUp 0.8s ease-out;
        }

        .animate-pulse {
            animation: pulse 2s cubic-bezier(0.4, 0, 0.6, 1) infinite;
        }

        .animate-slide-in-left {
            animation: slideInLeft 0.8s ease-out;
        }

        .animate-slide-in-right {
            animation: slideInRight 0.8s ease-out;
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

        /* HIPAA Compliance Page Styles */
        .hipaa-hero {
            padding: 8rem 0 4rem;
            text-align: center;
            background: linear-gradient(135deg, rgba(59, 130, 246, 0.1) 0%, rgba(140, 179, 105, 0.1) 100%);
            position: relative;
            overflow: hidden;
        }

        .hipaa-hero::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: 
                radial-gradient(circle at 20% 80%, rgba(59, 130, 246, 0.1) 0%, transparent 50%),
                radial-gradient(circle at 80% 20%, rgba(140, 179, 105, 0.1) 0%, transparent 50%);
            pointer-events: none;
        }

        .hipaa-hero h1 {
            font-size: 3.5rem;
            margin-bottom: 1rem;
            background: linear-gradient(90deg, var(--hipaa-blue), var(--primary));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .hipaa-badge {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: linear-gradient(90deg, var(--hipaa-blue), var(--hipaa-green));
            color: white;
            padding: 0.5rem 1.5rem;
            border-radius: 2rem;
            font-weight: 600;
            margin: 1.5rem 0;
            box-shadow: 0 4px 15px rgba(59, 130, 246, 0.3);
        }

        .hipaa-hero p {
            font-size: 1.25rem;
            color: var(--text-gray-color);
            max-width: 800px;
            margin: 0 auto;
        }

        .compliance-content {
            padding: 4rem 0;
        }

        .compliance-container {
            max-width: 1000px;
            margin: 0 auto;
        }

        .compliance-section {
            margin-bottom: 3rem;
            padding: 2rem;
            background: var(--surface-color);
            border-radius: 1rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
            position: relative;
            overflow: hidden;
        }

        .compliance-section::before {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background: linear-gradient(to bottom, var(--hipaa-blue), var(--primary));
        }

        .compliance-section:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px -5px var(--shadow-color);
        }

        .compliance-section h2 {
            font-size: 1.75rem;
            margin-bottom: 1.5rem;
            color: var(--hipaa-blue);
            display: flex;
            align-items: center;
            gap: 0.75rem;
        }

        .compliance-section h3 {
            font-size: 1.25rem;
            margin: 1.5rem 0 0.75rem;
            color: var(--text-color);
            padding-left: 0.5rem;
            border-left: 3px solid var(--hipaa-green);
        }

        .compliance-section h4 {
            font-size: 1.1rem;
            margin: 1.25rem 0 0.5rem;
            color: var(--text-color);
        }

        .compliance-section p {
            margin-bottom: 1rem;
            color: var(--text-gray-color);
            line-height: 1.8;
        }

        .compliance-section ul, .compliance-section ol {
            margin: 1rem 0 1.5rem 2rem;
            color: var(--text-gray-color);
        }

        .compliance-section li {
            margin-bottom: 0.5rem;
            line-height: 1.6;
            position: relative;
            padding-left: 0.5rem;
        }

        .compliance-section li::marker {
            color: var(--hipaa-blue);
        }

        .compliance-section strong {
            color: var(--text-color);
            font-weight: 600;
        }

        .compliance-section em {
            color: var(--text-gray-color);
            font-style: italic;
        }

        /* HIPAA Specific Components */
        .hipaa-highlight {
            background: linear-gradient(120deg, rgba(59, 130, 246, 0.1) 0%, rgba(140, 179, 105, 0.1) 100%);
            border-left: 4px solid var(--hipaa-blue);
            padding: 1.5rem;
            margin: 2rem 0;
            border-radius: 0.5rem;
            position: relative;
        }

        .hipaa-highlight::before {
            content: 'HIPAA';
            position: absolute;
            top: -12px;
            left: 1.5rem;
            background: var(--hipaa-blue);
            color: white;
            padding: 0.25rem 1rem;
            border-radius: 1rem;
            font-size: 0.75rem;
            font-weight: 600;
            letter-spacing: 0.05em;
        }

        .hipaa-highlight p {
            margin: 0;
            color: var(--text-color);
            font-weight: 500;
        }

        .warning-box {
            background: linear-gradient(120deg, rgba(239, 68, 68, 0.1) 0%, rgba(239, 68, 68, 0.05) 100%);
            border-left: 4px solid var(--hipaa-red);
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-radius: 0.5rem;
        }

        .warning-box h4 {
            color: var(--hipaa-red);
            margin-top: 0;
        }

        .success-box {
            background: linear-gradient(120deg, rgba(16, 185, 129, 0.1) 0%, rgba(16, 185, 129, 0.05) 100%);
            border-left: 4px solid var(--hipaa-green);
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-radius: 0.5rem;
        }

        .success-box h4 {
            color: var(--hipaa-green);
            margin-top: 0;
        }

        .info-box {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
            padding: 1.5rem;
            background: rgba(59, 130, 246, 0.05);
            border-radius: 0.75rem;
            margin: 1.5rem 0;
            border: 1px solid rgba(59, 130, 246, 0.2);
        }

        .info-icon {
            color: var(--hipaa-blue);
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

        /* HIPAA Safeguards Grid */
        .safeguards-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 1.5rem;
            margin: 2rem 0;
        }

        .safeguard-card {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 0.75rem;
            padding: 1.5rem;
            transition: all 0.3s ease;
        }

        .safeguard-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px -5px var(--shadow-color);
            border-color: var(--hipaa-blue);
        }

        .safeguard-icon {
            font-size: 2.5rem;
            margin-bottom: 1rem;
            color: var(--hipaa-blue);
        }

        .safeguard-title {
            font-size: 1.25rem;
            font-weight: 600;
            margin-bottom: 0.75rem;
            color: var(--text-color);
        }

        .safeguard-description {
            color: var(--text-gray-color);
            font-size: 0.875rem;
            line-height: 1.6;
        }

        .safeguard-list {
            margin-top: 0.75rem;
            font-size: 0.875rem;
        }

        .safeguard-list li {
            margin-bottom: 0.25rem;
            padding-left: 0;
        }

        .safeguard-list li::before {
            content: '✓';
            color: var(--hipaa-green);
            font-weight: bold;
            display: inline-block;
            width: 1em;
            margin-left: -1em;
        }

        /* Compliance Checklist */
        .checklist-container {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 1rem;
            padding: 2rem;
            margin: 3rem 0;
        }

        .checklist-item {
            display: flex;
            align-items: flex-start;
            gap: 1rem;
            padding: 1rem;
            border-bottom: 1px solid var(--border-color);
        }

        .checklist-item:last-child {
            border-bottom: none;
        }

        .checklist-checkbox {
            width: 24px;
            height: 24px;
            border: 2px solid var(--hipaa-green);
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
            margin-top: 0.25rem;
        }

        .checklist-checkbox.checked {
            background: var(--hipaa-green);
            color: white;
        }

        .checklist-content h4 {
            margin-bottom: 0.5rem;
            color: var(--text-color);
        }

        .checklist-content p {
            margin: 0;
            color: var(--text-gray-color);
            font-size: 0.875rem;
        }

        /* BAA Information */
        .baa-section {
            background: linear-gradient(135deg, rgba(59, 130, 246, 0.05) 0%, rgba(140, 179, 105, 0.05) 100%);
            border: 2px dashed var(--hipaa-blue);
            border-radius: 1rem;
            padding: 2.5rem;
            margin: 3rem 0;
            text-align: center;
        }

        .baa-section h3 {
            color: var(--hipaa-blue);
            margin-top: 0;
        }

        .btn-baa {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: var(--hipaa-blue);
            color: white;
            padding: 0.75rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
            margin-top: 1rem;
        }

        .btn-baa:hover {
            background: var(--primary);
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(59, 130, 246, 0.3);
        }

        /* Compliance Metrics */
        .metrics-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin: 3rem 0;
        }

        .metric-card {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 0.75rem;
            padding: 1.5rem;
            text-align: center;
            transition: all 0.3s ease;
        }

        .metric-card:hover {
            border-color: var(--hipaa-blue);
            box-shadow: 0 8px 20px var(--shadow-color);
        }

        .metric-value {
            font-size: 2.5rem;
            font-weight: 700;
            color: var(--hipaa-blue);
            margin-bottom: 0.5rem;
        }

        .metric-label {
            font-size: 0.875rem;
            color: var(--text-gray-color);
            font-weight: 500;
        }

        /* Resources Section */
        .resources-section {
            background: var(--surface-color);
            border-radius: 1rem;
            padding: 2.5rem;
            margin: 3rem 0;
        }

        .resources-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 1.5rem;
            margin-top: 1.5rem;
        }

        .resource-card {
            background: var(--background-color);
            border: 1px solid var(--border-color);
            border-radius: 0.75rem;
            padding: 1.5rem;
            transition: all 0.3s ease;
        }

        .resource-card:hover {
            transform: translateY(-3px);
            border-color: var(--hipaa-blue);
            box-shadow: 0 8px 20px var(--shadow-color);
        }

        .resource-icon {
            color: var(--hipaa-blue);
            font-size: 2rem;
            margin-bottom: 1rem;
        }

        .resource-title {
            font-size: 1.1rem;
            font-weight: 600;
            margin-bottom: 0.5rem;
            color: var(--text-color);
        }

        .resource-description {
            color: var(--text-gray-color);
            font-size: 0.875rem;
            margin-bottom: 1rem;
        }

        .resource-link {
            color: var(--hipaa-blue);
            font-size: 0.875rem;
            font-weight: 500;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 0.25rem;
        }

        .resource-link:hover {
            text-decoration: underline;
        }

        /* Last Updated */
        .last-updated {
            text-align: center;
            padding: 2rem;
            color: var(--text-gray-color);
            font-size: 0.875rem;
            border-top: 1px solid var(--border-color);
            margin-top: 4rem;
        }

        /* Contact Section */
        .contact-section {
            text-align: center;
            padding: 3rem;
            background: var(--surface-color);
            border-radius: 1rem;
            margin: 4rem 0;
            border: 2px solid var(--hipaa-blue);
        }

        .contact-section h3 {
            margin-bottom: 1rem;
            color: var(--hipaa-blue);
        }

        .contact-section p {
            margin-bottom: 1.5rem;
            color: var(--text-gray-color);
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        .btn-contact {
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            background: var(--hipaa-blue);
            color: white;
            padding: 0.75rem 2rem;
            border-radius: 0.5rem;
            font-weight: 600;
            text-decoration: none;
            transition: all 0.3s ease;
        }

        .btn-contact:hover {
            background: var(--primary);
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(59, 130, 246, 0.3);
        }

        /* Back to Top Button */
        .back-to-top {
            position: fixed;
            bottom: 2rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            background: var(--hipaa-blue);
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
            background: var(--primary);
        }

        /* Dark Mode Toggle */
        .dark-mode-toggle {
            position: fixed;
            bottom: 5rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            border-radius: 50%;
            background: var(--hipaa-blue);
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
            .hipaa-hero {
                padding: 6rem 0 3rem;
            }

            .hipaa-hero h1 {
                font-size: 2.5rem;
            }

            .hipaa-hero p {
                font-size: 1.1rem;
                padding: 0 1rem;
            }

            .compliance-section {
                padding: 1.5rem;
            }

            .compliance-section h2 {
                font-size: 1.5rem;
            }

            .compliance-section h3 {
                font-size: 1.1rem;
            }

            .safeguards-grid {
                grid-template-columns: 1fr;
            }

            .metrics-grid {
                grid-template-columns: 1fr;
            }
        }

        /* Print Styles */
        @media print {
            .modern-header,
            .dark-mode-toggle,
            .back-to-top,
            footer,
            .btn-baa,
            .btn-contact {
                display: none;
            }

            body {
                background: white;
                color: black;
            }

            .compliance-section {
                break-inside: avoid;
                box-shadow: none;
                border: 1px solid #ddd;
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

    <!-- HIPAA Compliance Hero Section -->
    <section class="hipaa-hero">
        <div class="container">
            <h1 class="animate-fade-in-up">HIPAA Compliance</h1>
            <div class="hipaa-badge animate-fade-in-up" style="animation-delay: 0.1s">
                <span class="material-icons-outlined">verified</span>
                <span>Fully HIPAA Compliant Platform</span>
            </div>
            <p class="animate-fade-in-up" style="animation-delay: 0.2s">
                CareSuite is designed, built, and operated to meet the stringent requirements of the Health Insurance Portability and Accountability Act (HIPAA). We provide healthcare-grade security and privacy for all protected health information (PHI).
            </p>
            
            <div class="metrics-grid animate-fade-in-up" style="animation-delay: 0.3s">
                <div class="metric-card">
                    <div class="metric-value">100%</div>
                    <div class="metric-label">HIPAA Compliance</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">256-bit</div>
                    <div class="metric-label">End-to-End Encryption</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">24/7</div>
                    <div class="metric-label">Security Monitoring</div>
                </div>
                <div class="metric-card">
                    <div class="metric-value">99.9%</div>
                    <div class="metric-label">Uptime SLA</div>
                </div>
            </div>
        </div>
    </section>

    <!-- HIPAA Compliance Content -->
    <section class="compliance-content">
        <div class="container compliance-container">
            <!-- What is HIPAA Section -->
            <div class="compliance-section animate-fade-in-up">
                <h2>
                    <span class="material-icons-outlined">info</span>
                    What is HIPAA?
                </h2>
                <p>The <strong>Health Insurance Portability and Accountability Act (HIPAA)</strong> is a federal law that sets standards for protecting sensitive patient health information. Any organization that handles Protected Health Information (PHI) must comply with HIPAA regulations.</p>
                
                <div class="hipaa-highlight">
                    <p><strong>Protected Health Information (PHI)</strong> includes any information about health status, provision of healthcare, or payment for healthcare that can be linked to an individual.</p>
                </div>
                
                <h3>Key HIPAA Rules</h3>
                <div class="safeguards-grid">
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">privacy_tip</div>
                        <h4 class="safeguard-title">Privacy Rule</h4>
                        <p class="safeguard-description">Establishes national standards to protect individuals' medical records and other personal health information.</p>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">security</div>
                        <h4 class="safeguard-title">Security Rule</h4>
                        <p class="safeguard-description">Sets standards for protecting electronic PHI through administrative, physical, and technical safeguards.</p>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">report</div>
                        <h4 class="safeguard-title">Breach Notification Rule</h4>
                        <p class="safeguard-description">Requires covered entities to notify individuals when their PHI is compromised.</p>
                    </div>
                </div>
            </div>

            <!-- CareSuite HIPAA Compliance -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.1s">
                <h2>
                    <span class="material-icons-outlined">verified_user</span>
                    CareSuite HIPAA Compliance
                </h2>
                <p>CareSuite is designed from the ground up to be HIPAA compliant. We implement comprehensive safeguards to ensure the confidentiality, integrity, and availability of PHI.</p>
                
                <div class="success-box">
                    <h4>Business Associate Agreement (BAA)</h4>
                    <p>CareSuite offers and signs Business Associate Agreements (BAAs) with all covered entities who use our platform. Our BAA clearly defines our responsibilities as a Business Associate under HIPAA.</p>
                </div>
                
                <h3>Our Commitment</h3>
                <ul>
                    <li>Full compliance with HIPAA Privacy, Security, and Breach Notification Rules</li>
                    <li>Annual third-party security audits and penetration testing</li>
                    <li>Regular employee HIPAA training and certification</li>
                    <li>Comprehensive risk assessments and management</li>
                    <li>Secure data backup and disaster recovery</li>
                </ul>
            </div>

            <!-- Technical Safeguards -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.2s">
                <h2>
                    <span class="material-icons-outlined">dns</span>
                    Technical Safeguards
                </h2>
                <p>We implement robust technical safeguards to protect electronic PHI (ePHI) throughout its lifecycle.</p>
                
                <div class="safeguards-grid">
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">lock</div>
                        <h4 class="safeguard-title">Access Controls</h4>
                        <ul class="safeguard-list">
                            <li>Unique user identification</li>
                            <li>Emergency access procedures</li>
                            <li>Automatic logoff</li>
                            <li>Encryption and decryption</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">vpn_lock</div>
                        <h4 class="safeguard-title">Transmission Security</h4>
                        <ul class="safeguard-list">
                            <li>TLS 1.2+ encryption</li>
                            <li>256-bit AES encryption</li>
                            <li>Secure data transmission</li>
                            <li>Encrypted API endpoints</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">storage</div>
                        <h4 class="safeguard-title">Data Encryption</h4>
                        <ul class="safeguard-list">
                            <li>Encryption at rest</li>
                            <li>Encryption in transit</li>
                            <li>Encrypted backups</li>
                            <li>Key management</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">monitor_heart</div>
                        <h4 class="safeguard-title">Audit Controls</h4>
                        <ul class="safeguard-list">
                            <li>Activity logging</li>
                            <li>Access monitoring</li>
                            <li>Real-time alerts</li>
                            <li>Audit trail retention</li>
                        </ul>
                    </div>
                </div>
                
                <div class="info-box">
                    <span class="material-icons-outlined info-icon">shield</span>
                    <div class="info-content">
                        <h4>Security Certifications</h4>
                        <p>CareSuite infrastructure is hosted on HIPAA-compliant AWS data centers with SOC 2 Type II, ISO 27001, and other security certifications.</p>
                    </div>
                </div>
            </div>

            <!-- Administrative Safeguards -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.3s">
                <h2>
                    <span class="material-icons-outlined">admin_panel_settings</span>
                    Administrative Safeguards
                </h2>
                <p>We implement comprehensive administrative safeguards to manage the conduct of our workforce in relation to the protection of PHI.</p>
                
                <h3>Policies and Procedures</h3>
                <ul>
                    <li><strong>Security Management Process:</strong> Risk analysis and management</li>
                    <li><strong>Workforce Security:</strong> Authorization, supervision, and clearance procedures</li>
                    <li><strong>Information Access Management:</strong> Role-based access controls</li>
                    <li><strong>Security Awareness Training:</strong> Regular HIPAA training for all employees</li>
                    <li><strong>Contingency Plan:</strong> Data backup, disaster recovery, and emergency operations</li>
                </ul>
                
                <div class="checklist-container">
                    <h3>Administrative Controls Checklist</h3>
                    <div class="checklist-item">
                        <div class="checklist-checkbox checked">
                            <span class="material-icons-outlined">check</span>
                        </div>
                        <div class="checklist-content">
                            <h4>Risk Analysis & Management</h4>
                            <p>Regular risk assessments and implementation of security measures to mitigate identified risks</p>
                        </div>
                    </div>
                    
                    <div class="checklist-item">
                        <div class="checklist-checkbox checked">
                            <span class="material-icons-outlined">check</span>
                        </div>
                        <div class="checklist-content">
                            <h4>Employee Training</h4>
                            <p>Comprehensive HIPAA training for all employees with annual refresher courses</p>
                        </div>
                    </div>
                    
                    <div class="checklist-item">
                        <div class="checklist-checkbox checked">
                            <span class="material-icons-outlined">check</span>
                        </div>
                        <div class="checklist-content">
                            <h4>Incident Response</h4>
                            <p>Established procedures for identifying, reporting, and responding to security incidents</p>
                        </div>
                    </div>
                    
                    <div class="checklist-item">
                        <div class="checklist-checkbox checked">
                            <span class="material-icons-outlined">check</span>
                        </div>
                        <div class="checklist-content">
                            <h4>Business Associate Management</h4>
                            <p>Vetting and management of all vendors who handle PHI with signed BAAs</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Physical Safeguards -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.4s">
                <h2>
                    <span class="material-icons-outlined">business</span>
                    Physical Safeguards
                </h2>
                <p>We implement physical safeguards to protect electronic information systems and related buildings and equipment from natural and environmental hazards, and unauthorized intrusion.</p>
                
                <div class="safeguards-grid">
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">location_on</div>
                        <h4 class="safeguard-title">Facility Access Controls</h4>
                        <ul class="safeguard-list">
                            <li>24/7 physical security</li>
                            <li>Biometric access controls</li>
                            <li>Security cameras</li>
                            <li>Visitor management</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">power</div>
                        <h4 class="safeguard-title">Infrastructure Security</h4>
                        <ul class="safeguard-list">
                            <li>Redundant power systems</li>
                            <li>Climate control</li>
                            <li>Fire suppression</li>
                            <li>Seismic protection</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">devices</div>
                        <h4 class="safeguard-title">Device & Media Controls</h4>
                        <ul class="safeguard-list">
                            <li>Device encryption</li>
                            <li>Secure disposal</li>
                            <li>Media reuse controls</li>
                            <li>Asset tracking</li>
                        </ul>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">backup</div>
                        <h4 class="safeguard-title">Data Center Security</h4>
                        <ul class="safeguard-list">
                            <li>Tier III+ data centers</li>
                            <li>Multiple geographic regions</li>
                            <li>Redundant networks</li>
                            <li>DDoS protection</li>
                        </ul>
                    </div>
                </div>
            </div>

            <!-- Business Associate Agreement Section -->
            <div class="baa-section animate-fade-in-up" style="animation-delay: 0.5s">
                <h3>Business Associate Agreement (BAA)</h3>
                <p>CareSuite offers and signs Business Associate Agreements with all covered entities who use our platform. Our BAA clearly outlines our responsibilities and commitments for protecting PHI.</p>
                <p><strong>Key BAA Provisions:</strong></p>
                <ul style="text-align: left; display: inline-block; margin: 1rem auto;">
                    <li>Permitted uses and disclosures of PHI</li>
                    <li>Appropriate safeguards for PHI protection</li>
                    <li>Reporting of security incidents and breaches</li>
                    <li>Subcontractor management requirements</li>
                    <li>Return or destruction of PHI upon termination</li>
                </ul>
                <a href="Contact_us.jsp" class="btn-baa">
                    <span class="material-icons-outlined">description</span>
                    Request BAA Document
                </a>
            </div>

            <!-- Breach Notification -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.6s">
                <h2>
                    <span class="material-icons-outlined">notifications_active</span>
                    Breach Notification Procedures
                </h2>
                <p>CareSuite follows strict breach notification procedures in accordance with HIPAA requirements.</p>
                
                <div class="warning-box">
                    <h4>Breach Notification Timeline</h4>
                    <p>In the event of a breach involving unsecured PHI, CareSuite will notify affected individuals, the Secretary of HHS, and in some cases, the media, within the following timelines:</p>
                    <ul>
                        <li><strong>Individuals:</strong> Without unreasonable delay, but no later than 60 days after discovery</li>
                        <li><strong>HHS Secretary:</strong> Within 60 days if affecting 500+ individuals; annually for smaller breaches</li>
                        <li><strong>Media:</strong> For breaches affecting 500+ individuals in a state or jurisdiction</li>
                    </ul>
                </div>
                
                <h3>Incident Response Process</h3>
                <ol>
                    <li><strong>Detection:</strong> 24/7 security monitoring and alerting</li>
                    <li><strong>Containment:</strong> Immediate isolation of affected systems</li>
                    <li><strong>Investigation:</strong> Comprehensive forensic analysis</li>
                    <li><strong>Notification:</strong> Timely communication with affected parties</li>
                    <li><strong>Remediation:</strong> Implementation of corrective measures</li>
                    <li><strong>Documentation:</strong> Detailed incident report and lessons learned</li>
                </ol>
            </div>

            <!-- Patient Rights -->
            <div class="compliance-section animate-fade-in-up" style="animation-delay: 0.7s">
                <h2>
                    <span class="material-icons-outlined">handshake</span>
                    Patient Rights Under HIPAA
                </h2>
                <p>CareSuite supports healthcare providers in upholding patient rights as required by HIPAA.</p>
                
                <div class="safeguards-grid">
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">visibility</div>
                        <h4 class="safeguard-title">Right to Access</h4>
                        <p class="safeguard-description">Patients can access and obtain copies of their health information.</p>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">edit</div>
                        <h4 class="safeguard-title">Right to Amend</h4>
                        <p class="safeguard-description">Patients can request amendments to their health information.</p>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">account_balance</div>
                        <h4 class="safeguard-title">Right to Accounting</h4>
                        <p class="safeguard-description">Patients can receive an accounting of disclosures of their PHI.</p>
                    </div>
                    
                    <div class="safeguard-card">
                        <div class="safeguard-icon material-icons-outlined">privacy_tip</div>
                        <h4 class="safeguard-title">Right to Restrict</h4>
                        <p class="safeguard-description">Patients can request restrictions on certain uses and disclosures.</p>
                    </div>
                </div>
                
                <div class="info-box">
                    <span class="material-icons-outlined info-icon">support_agent</span>
                    <div class="info-content">
                        <h4>Patient Support</h4>
                        <p>CareSuite provides tools and features that enable healthcare providers to easily fulfill patient rights requests in compliance with HIPAA requirements.</p>
                    </div>
                </div>
            </div>

            <!-- Resources & Documentation -->
            <div class="resources-section animate-fade-in-up" style="animation-delay: 0.8s">
                <h2>
                    <span class="material-icons-outlined">library_books</span>
                    Resources & Documentation
                </h2>
                <p>Access our comprehensive HIPAA compliance documentation and resources.</p>
                
                <div class="resources-grid">
                    <div class="resource-card">
                        <div class="resource-icon material-icons-outlined">description</div>
                        <h4 class="resource-title">Compliance Whitepaper</h4>
                        <p class="resource-description">Detailed documentation of our HIPAA compliance framework and controls.</p>
                        <a href="#" class="resource-link">
                            Download PDF
                            <span class="material-icons-outlined" style="font-size: 1rem;">download</span>
                        </a>
                    </div>
                    
                    <div class="resource-card">
                        <div class="resource-icon material-icons-outlined">security</div>
                        <h4 class="resource-title">Security Overview</h4>
                        <p class="resource-description">Comprehensive overview of our security architecture and practices.</p>
                        <a href="#" class="resource-link">
                            View Document
                            <span class="material-icons-outlined" style="font-size: 1rem;">open_in_new</span>
                        </a>
                    </div>
                    
                    <div class="resource-card">
                        <div class="resource-icon material-icons-outlined">gavel</div>
                        <h4 class="resource-title">BAA Template</h4>
                        <p class="resource-description">Sample Business Associate Agreement template for review.</p>
                        <a href="#" class="resource-link">
                            Download Template
                            <span class="material-icons-outlined" style="font-size: 1rem;">download</span>
                        </a>
                    </div>
                    
                    <div class="resource-card">
                        <div class="resource-icon material-icons-outlined">checklist</div>
                        <h4 class="resource-title">Compliance Checklist</h4>
                        <p class="resource-description">HIPAA compliance checklist for healthcare organizations.</p>
                        <a href="#" class="resource-link">
                            Download Checklist
                            <span class="material-icons-outlined" style="font-size: 1rem;">download</span>
                        </a>
                    </div>
                </div>
            </div>

            <!-- Contact Section -->
            <div class="contact-section animate-fade-in-up" style="animation-delay: 0.9s">
                <h3>HIPAA Compliance Questions?</h3>
                <p>Our compliance team is available to answer any questions about our HIPAA compliance, security practices, or Business Associate Agreements.</p>
                <a href="Contact_us.jsp" class="btn-contact">
                    <span class="material-icons-outlined">mail</span>
                    Contact Compliance Team
                </a>
            </div>

            <!-- Last Updated -->
            <div class="last-updated animate-fade-in-up" style="animation-delay: 1s">
                <p><strong>Last Updated:</strong> December 1, 2023</p>
                <p>This HIPAA Compliance documentation is reviewed and updated regularly to reflect current practices and regulatory requirements.</p>
                <p><strong>Compliance Status:</strong> Fully Compliant | <strong>Next Audit Date:</strong> March 31, 2024</p>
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
                        <li><a href="hipaa_compliance.jsp" class="footer-link">HIPAA Compliance</a></li>
                    </ul>
                </div>
            </div>
            <div class="footer-divider">
                © 2023 CareSuite. All rights reserved. | HIPAA Compliant Healthcare Platform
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
                    (currentPage === 'hipaa_compliance.jsp' && link.textContent.includes('HIPAA'))) {
                    link.classList.add('active');
                }
            });
            
            // Animate metrics on scroll
            const metricValues = document.querySelectorAll('.metric-value');
            const observerOptions = {
                threshold: 0.5,
                rootMargin: '0px 0px -50px 0px'
            };
            
            const metricObserver = new IntersectionObserver((entries) => {
                entries.forEach(entry => {
                    if (entry.isIntersecting) {
                        const metric = entry.target;
                        const finalValue = metric.textContent;
                        metric.textContent = '0';
                        
                        let current = 0;
                        const increment = parseInt(finalValue) / 50;
                        const timer = setInterval(() => {
                            current += increment;
                            if (current >= parseInt(finalValue)) {
                                metric.textContent = finalValue;
                                clearInterval(timer);
                            } else {
                                metric.textContent = Math.floor(current) + (finalValue.includes('%') ? '%' : '');
                            }
                        }, 20);
                        
                        metricObserver.unobserve(metric);
                    }
                });
            }, observerOptions);
            
            metricValues.forEach(metric => {
                metricObserver.observe(metric);
            });
            
            // Interactive checklist
            const checklistItems = document.querySelectorAll('.checklist-item');
            checklistItems.forEach(item => {
                item.addEventListener('click', () => {
                    const checkbox = item.querySelector('.checklist-checkbox');
                    checkbox.classList.toggle('checked');
                    
                    if (checkbox.classList.contains('checked')) {
                        checkbox.innerHTML = '<span class="material-icons-outlined">check</span>';
                    } else {
                        checkbox.innerHTML = '';
                    }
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

        // Back to Top Functionality
        const backToTop = document.getElementById('backToTop');
        backToTop.addEventListener('click', () => {
            window.scrollTo({
                top: 0,
                behavior: 'smooth'
            });
        });

        // Compliance sections animation on scroll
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
        
        // Observe compliance sections
        document.querySelectorAll('.compliance-section, .resources-section, .baa-section, .contact-section, .last-updated').forEach(el => {
            observer.observe(el);
        });

        // Add hover effect to safeguard cards
        const safeguardCards = document.querySelectorAll('.safeguard-card, .resource-card, .metric-card');
        safeguardCards.forEach(card => {
            card.addEventListener('mouseenter', () => {
                card.style.transform = 'translateY(-5px)';
            });
            
            card.addEventListener('mouseleave', () => {
                card.style.transform = 'translateY(0)';
            });
        });

        // Print functionality
        const printButton = document.createElement('button');
        printButton.innerHTML = '<span class="material-icons-outlined">print</span>';
        printButton.style.cssText = `
            position: fixed;
            bottom: 8rem;
            right: 2rem;
            width: 50px;
            height: 50px;
            background: var(--hipaa-blue);
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
            z-index: 100;
            transition: all 0.3s ease;
            border: none;
            font-family: inherit;
        `;
        printButton.addEventListener('mouseenter', () => {
            printButton.style.transform = 'scale(1.1)';
            printButton.style.boxShadow = '0 6px 16px rgba(0, 0, 0, 0.3)';
        });
        printButton.addEventListener('mouseleave', () => {
            printButton.style.transform = 'scale(1)';
            printButton.style.boxShadow = '0 4px 12px rgba(0, 0, 0, 0.2)';
        });
        printButton.addEventListener('click', () => {
            window.print();
        });
        document.body.appendChild(printButton);

        // Download resource links
        document.querySelectorAll('.resource-link').forEach(link => {
            link.addEventListener('click', function(e) {
                e.preventDefault();
                const resourceType = this.closest('.resource-card').querySelector('.resource-title').textContent;
                
                // Show download notification
                const notification = document.createElement('div');
                notification.style.cssText = `
                    position: fixed;
                    bottom: 20px;
                    left: 50%;
                    transform: translateX(-50%);
                    background: var(--hipaa-green);
                    color: white;
                    padding: 1rem 2rem;
                    border-radius: 0.5rem;
                    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
                    z-index: 1000;
                    font-weight: 500;
                    display: flex;
                    align-items: center;
                    gap: 0.5rem;
                `;
                notification.innerHTML = `
                    <span class="material-icons-outlined">download_done</span>
                    Preparing "${resourceType}" for download...
                `;
                document.body.appendChild(notification);
                
                setTimeout(() => {
                    notification.remove();
                    // In a real implementation, this would trigger an actual download
                    // For demo purposes, we'll just show a success message
                    notification.innerHTML = `
                        <span class="material-icons-outlined">check_circle</span>
                        "${resourceType}" download started
                    `;
                    notification.style.background = 'var(--hipaa-green)';
                    document.body.appendChild(notification);
                    
                    setTimeout(() => {
                        notification.remove();
                    }, 2000);
                }, 1500);
            });
        });

        // Pulse animation for HIPAA badge
        const hipaaBadge = document.querySelector('.hipaa-badge');
        setInterval(() => {
            hipaaBadge.classList.add('animate-pulse');
            setTimeout(() => {
                hipaaBadge.classList.remove('animate-pulse');
            }, 1000);
        }, 5000);
    </script>
</body>
</html>