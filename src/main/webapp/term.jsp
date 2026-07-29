<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Terms of Service | CareSuite - Healthcare Connected</title>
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

        /* Terms of Service Content Styles */
        .terms-hero {
            padding: 8rem 0 4rem;
            text-align: center;
            background: linear-gradient(135deg, rgba(140, 179, 105, 0.1) 0%, transparent 100%);
        }

        .terms-hero h1 {
            font-size: 3.5rem;
            margin-bottom: 1rem;
            background: linear-gradient(90deg, var(--primary), var(--primary-hover));
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        .terms-hero p {
            font-size: 1.25rem;
            color: var(--text-gray-color);
            max-width: 800px;
            margin: 0 auto;
        }

        .terms-content {
            padding: 4rem 0;
        }

        .terms-container {
            max-width: 900px;
            margin: 0 auto;
        }

        .terms-section {
            margin-bottom: 3rem;
            padding: 2rem;
            background: var(--surface-color);
            border-radius: 1rem;
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }

        .terms-section:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 25px -5px var(--shadow-color);
        }

        .terms-section h2 {
            font-size: 1.75rem;
            margin-bottom: 1.5rem;
            color: var(--primary);
            display: flex;
            align-items: center;
            gap: 0.75rem;
            padding-bottom: 0.5rem;
            border-bottom: 2px solid rgba(140, 179, 105, 0.2);
        }

        .terms-section h3 {
            font-size: 1.25rem;
            margin: 1.5rem 0 0.75rem;
            color: var(--text-color);
        }

        .terms-section h4 {
            font-size: 1.1rem;
            margin: 1.25rem 0 0.5rem;
            color: var(--text-color);
        }

        .terms-section p {
            margin-bottom: 1rem;
            color: var(--text-gray-color);
            line-height: 1.8;
        }

        .terms-section ul, .terms-section ol {
            margin: 1rem 0 1.5rem 2rem;
            color: var(--text-gray-color);
        }

        .terms-section li {
            margin-bottom: 0.5rem;
            line-height: 1.6;
        }

        .terms-section ol {
            list-style-type: decimal;
        }

        .terms-section ul {
            list-style-type: disc;
        }

        .terms-section strong {
            color: var(--text-color);
            font-weight: 600;
        }

        .terms-section em {
            color: var(--text-gray-color);
            font-style: italic;
        }

        .terms-highlight {
            background: linear-gradient(120deg, rgba(140, 179, 105, 0.1) 0%, rgba(91, 140, 90, 0.1) 100%);
            border-left: 4px solid var(--primary);
            padding: 1.5rem;
            margin: 2rem 0;
            border-radius: 0.5rem;
        }

        .terms-highlight p {
            margin: 0;
            color: var(--text-color);
            font-weight: 500;
        }

        .warning-box {
            background: linear-gradient(120deg, rgba(239, 68, 68, 0.1) 0%, rgba(239, 68, 68, 0.05) 100%);
            border-left: 4px solid #ef4444;
            padding: 1.5rem;
            margin: 1.5rem 0;
            border-radius: 0.5rem;
        }

        .warning-box h4 {
            color: #ef4444;
            margin-top: 0;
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

        .definition-list {
            margin: 1.5rem 0;
        }

        .definition-item {
            margin-bottom: 1rem;
            padding-left: 1rem;
            border-left: 3px solid var(--primary);
        }

        .definition-term {
            font-weight: 600;
            color: var(--text-color);
            margin-bottom: 0.25rem;
        }

        .definition-description {
            color: var(--text-gray-color);
            margin-left: 0.5rem;
        }

        .table-of-contents {
            background: var(--surface-color);
            border: 1px solid var(--border-color);
            border-radius: 1rem;
            padding: 2rem;
            margin: 3rem 0;
        }

        .table-of-contents h3 {
            margin-top: 0;
            color: var(--primary);
        }

        .toc-list {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(250px, 1fr));
            gap: 0.75rem;
            margin-top: 1.5rem;
        }

        .toc-item {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .toc-item a {
            color: var(--text-color);
            text-decoration: none;
            transition: color 0.2s ease;
        }

        .toc-item a:hover {
            color: var(--primary);
        }

        .toc-number {
            background: var(--primary);
            color: white;
            width: 24px;
            height: 24px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 0.75rem;
            font-weight: 600;
        }

        .last-updated {
            text-align: center;
            padding: 2rem;
            color: var(--text-gray-color);
            font-size: 0.875rem;
            border-top: 1px solid var(--border-color);
            margin-top: 4rem;
        }

        .acceptance-box {
            text-align: center;
            padding: 3rem;
            background: var(--surface-color);
            border-radius: 1rem;
            margin: 4rem 0;
            border: 2px dashed var(--primary);
        }

        .acceptance-box h3 {
            margin-bottom: 1rem;
            color: var(--text-color);
        }

        .acceptance-box p {
            margin-bottom: 1.5rem;
            color: var(--text-gray-color);
            max-width: 600px;
            margin-left: auto;
            margin-right: auto;
        }

        .btn-accept {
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

        .btn-accept:hover {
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
            .terms-hero {
                padding: 6rem 0 3rem;
            }

            .terms-hero h1 {
                font-size: 2.5rem;
            }

            .terms-hero p {
                font-size: 1.1rem;
                padding: 0 1rem;
            }

            .terms-section {
                padding: 1.5rem;
            }

            .terms-section h2 {
                font-size: 1.5rem;
            }

            .terms-section h3 {
                font-size: 1.1rem;
            }

            .toc-list {
                grid-template-columns: 1fr;
            }

            .table-of-contents {
                padding: 1.5rem;
            }
        }

        /* Print Styles */
        @media print {
            .modern-header,
            .dark-mode-toggle,
            .back-to-top,
            footer {
                display: none;
            }

            body {
                background: white;
                color: black;
            }

            .terms-section {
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

    <!-- Terms of Service Hero Section -->
    <section class="terms-hero">
        <div class="container">
            <h1 class="animate-fade-in-up">Terms of Service</h1>
            <p class="animate-fade-in-up" style="animation-delay: 0.2s">
                Please read these terms carefully before using CareSuite services. By accessing or using our platform, you agree to be bound by these terms.
            </p>
            <div class="info-box animate-fade-in-up" style="animation-delay: 0.4s; max-width: 800px; margin: 2rem auto;">
                <span class="material-icons-outlined info-icon">gavel</span>
                <div class="info-content">
                    <h4>Legal Agreement</h4>
                    <p>These Terms of Service constitute a legally binding agreement between you and CareSuite regarding your use of our healthcare management platform.</p>
                </div>
            </div>
        </div>
    </section>

    <!-- Table of Contents -->
    <section class="terms-content">
        <div class="container terms-container">
            <div class="table-of-contents animate-fade-in-up">
                <h3>Table of Contents</h3>
                <div class="toc-list">
                    <div class="toc-item">
                        <span class="toc-number">1</span>
                        <a href="#acceptance">Acceptance of Terms</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">2</span>
                        <a href="#eligibility">Eligibility</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">3</span>
                        <a href="#account">Account Registration</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">4</span>
                        <a href="#services">Services Description</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">5</span>
                        <a href="#user-responsibilities">User Responsibilities</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">6</span>
                        <a href="#privacy">Privacy & Data Protection</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">7</span>
                        <a href="#intellectual-property">Intellectual Property</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">8</span>
                        <a href="#fees">Fees & Payments</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">9</span>
                        <a href="#termination">Termination</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">10</span>
                        <a href="#disclaimer">Disclaimer of Warranties</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">11</span>
                        <a href="#limitation">Limitation of Liability</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">12</span>
                        <a href="#indemnification">Indemnification</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">13</span>
                        <a href="#governing-law">Governing Law</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">14</span>
                        <a href="#changes">Changes to Terms</a>
                    </div>
                    <div class="toc-item">
                        <span class="toc-number">15</span>
                        <a href="#contact">Contact Information</a>
                    </div>
                </div>
            </div>

            <!-- Acceptance of Terms -->
            <div class="terms-section animate-fade-in-up" id="acceptance">
                <h2>
                    <span class="material-icons-outlined">check_circle</span>
                    1. Acceptance of Terms
                </h2>
                <p>By accessing or using the CareSuite platform, website, mobile applications, or services (collectively, the "Services"), you agree to be bound by these Terms of Service ("Terms"). If you do not agree to these Terms, you may not access or use the Services.</p>
                
                <div class="terms-highlight">
                    <p><strong>Important:</strong> These Terms include our Privacy Policy and any other agreements referenced herein. Please review all documents carefully.</p>
                </div>
                
                <p>These Terms apply to all users of the Services, including patients, healthcare providers, medical staff, administrative personnel, and visitors to our website.</p>
            </div>

            <!-- Eligibility -->
            <div class="terms-section animate-fade-in-up" id="eligibility" style="animation-delay: 0.1s">
                <h2>
                    <span class="material-icons-outlined">verified_user</span>
                    2. Eligibility
                </h2>
                <p>To use our Services, you must:</p>
                <ol>
                    <li>Be at least 18 years of age</li>
                    <li>Have the legal capacity to enter into a binding contract</li>
                    <li>Not be prohibited from receiving our Services under applicable laws</li>
                    <li>Provide accurate and complete information during registration</li>
                </ol>
                
                <div class="warning-box">
                    <h4>Healthcare Provider Requirements</h4>
                    <p>Healthcare providers using CareSuite must:</p>
                    <ul>
                        <li>Maintain valid professional licenses and credentials</li>
                        <li>Comply with all applicable healthcare regulations</li>
                        <li>Obtain necessary patient consents</li>
                        <li>Maintain professional liability insurance as required by law</li>
                    </ul>
                </div>
            </div>

            <!-- Account Registration -->
            <div class="terms-section animate-fade-in-up" id="account" style="animation-delay: 0.2s">
                <h2>
                    <span class="material-icons-outlined">person_add</span>
                    3. Account Registration
                </h2>
                <h3>3.1 Account Creation</h3>
                <p>To access certain features of the Services, you must create an account. You agree to:</p>
                <ul>
                    <li>Provide accurate, current, and complete information</li>
                    <li>Maintain and promptly update your account information</li>
                    <li>Maintain the security of your account credentials</li>
                    <li>Accept responsibility for all activities that occur under your account</li>
                    <li>Notify us immediately of any unauthorized access or use</li>
                </ul>
                
                <h3>3.2 Account Types</h3>
                <div class="definition-list">
                    <div class="definition-item">
                        <div class="definition-term">Patient Account</div>
                        <div class="definition-description">For individuals seeking healthcare services, managing appointments, and accessing medical records.</div>
                    </div>
                    <div class="definition-item">
                        <div class="definition-term">Provider Account</div>
                        <div class="definition-description">For licensed healthcare professionals providing medical services through the platform.</div>
                    </div>
                    <div class="definition-item">
                        <div class="definition-term">Administrative Account</div>
                        <div class="definition-description">For hospital or clinic staff managing appointments, records, and administrative functions.</div>
                    </div>
                </div>
            </div>

            <!-- Services Description -->
            <div class="terms-section animate-fade-in-up" id="services" style="animation-delay: 0.3s">
                <h2>
                    <span class="material-icons-outlined">medical_services</span>
                    4. Services Description
                </h2>
                <p>CareSuite provides a comprehensive healthcare management platform that includes:</p>
                
                <h3>4.1 Core Services</h3>
                <ul>
                    <li><strong>Appointment Management:</strong> Scheduling, rescheduling, and cancellation of medical appointments</li>
                    <li><strong>Electronic Health Records (EHR):</strong> Secure storage and management of patient health information</li>
                    <li><strong>Communication Tools:</strong> Secure messaging between patients and healthcare providers</li>
                    <li><strong>Billing Management:</strong> Processing of payments and insurance claims</li>
                    <li><strong>Prescription Management:</strong> Electronic prescription services</li>
                </ul>
                
                <h3>4.2 Service Limitations</h3>
                <div class="warning-box">
                    <h4>Medical Emergency Disclaimer</h4>
                    <p><strong>CareSuite is NOT for medical emergencies.</strong> In case of a medical emergency, please call your local emergency number immediately or go to the nearest emergency room.</p>
                    <p>Our Services do not provide medical advice, diagnosis, or treatment. All medical decisions should be made in consultation with qualified healthcare professionals.</p>
                </div>
            </div>

            <!-- User Responsibilities -->
            <div class="terms-section animate-fade-in-up" id="user-responsibilities" style="animation-delay: 0.4s">
                <h2>
                    <span class="material-icons-outlined">assignment</span>
                    5. User Responsibilities
                </h2>
                <h3>5.1 General Responsibilities</h3>
                <p>You agree to:</p>
                <ol>
                    <li>Use the Services only for lawful purposes</li>
                    <li>Provide accurate and truthful information</li>
                    <li>Respect the privacy and confidentiality of others</li>
                    <li>Not engage in fraudulent, abusive, or harmful activities</li>
                    <li>Not attempt to circumvent security measures</li>
                    <li>Not use the Services to violate any laws or regulations</li>
                </ol>
                
                <h3>5.2 Healthcare Provider Responsibilities</h3>
                <p>Healthcare providers using CareSuite must:</p>
                <ul>
                    <li>Maintain professional standards of care</li>
                    <li>Obtain informed consent from patients</li>
                    <li>Maintain accurate and complete medical records</li>
                    <li>Comply with all applicable healthcare regulations</li>
                    <li>Report adverse events as required by law</li>
                </ul>
                
                <h3>5.3 Patient Responsibilities</h3>
                <p>Patients using CareSuite must:</p>
                <ul>
                    <li>Provide accurate medical history</li>
                    <li>Follow healthcare provider instructions</li>
                    <li>Keep appointment commitments or cancel in advance</li>
                    <li>Provide accurate insurance information</li>
                    <li>Pay for services as agreed</li>
                </ul>
            </div>

            <!-- Privacy & Data Protection -->
            <div class="terms-section animate-fade-in-up" id="privacy" style="animation-delay: 0.5s">
                <h2>
                    <span class="material-icons-outlined">privacy_tip</span>
                    6. Privacy & Data Protection
                </h2>
                <h3>6.1 HIPAA Compliance</h3>
                <p>CareSuite complies with the Health Insurance Portability and Accountability Act (HIPAA) and other applicable privacy laws. We maintain appropriate administrative, physical, and technical safeguards to protect Protected Health Information (PHI).</p>
                
                <h3>6.2 Data Usage</h3>
                <p>We collect, use, and disclose personal and health information as described in our <a href="privacy_policy.jsp" style="color: var(--primary);">Privacy Policy</a>. By using our Services, you consent to such collection, use, and disclosure.</p>
                
                <h3>6.3 Data Security</h3>
                <p>We implement industry-standard security measures, including:</p>
                <ul>
                    <li>End-to-end encryption for sensitive data</li>
                    <li>Regular security audits and testing</li>
                    <li>Access controls and authentication mechanisms</li>
                    <li>Secure data backup and recovery procedures</li>
                </ul>
                
                <div class="info-box">
                    <span class="material-icons-outlined info-icon">security</span>
                    <div class="info-content">
                        <h4>Business Associate Agreement</h4>
                        <p>Healthcare providers may be required to sign a Business Associate Agreement (BAA) with CareSuite to ensure HIPAA compliance for shared PHI.</p>
                    </div>
                </div>
            </div>

            <!-- Intellectual Property -->
            <div class="terms-section animate-fade-in-up" id="intellectual-property" style="animation-delay: 0.6s">
                <h2>
                    <span class="material-icons-outlined">copyright</span>
                    7. Intellectual Property
                </h2>
                <h3>7.1 Ownership</h3>
                <p>All intellectual property rights in the Services, including software, design, logos, trademarks, and content, are owned by CareSuite or our licensors. You are granted a limited, non-exclusive, non-transferable license to use the Services for their intended purpose.</p>
                
                <h3>7.2 User Content</h3>
                <p>You retain ownership of any content you submit to the Services. However, you grant CareSuite a worldwide, royalty-free license to use, reproduce, modify, and display such content to provide the Services.</p>
                
                <h3>7.3 Restrictions</h3>
                <p>You may not:</p>
                <ul>
                    <li>Copy, modify, or create derivative works of the Services</li>
                    <li>Reverse engineer, decompile, or disassemble the software</li>
                    <li>Remove any copyright or proprietary notices</li>
                    <li>Use the Services to develop competing products</li>
                </ul>
            </div>

            <!-- Fees & Payments -->
            <div class="terms-section animate-fade-in-up" id="fees" style="animation-delay: 0.7s">
                <h2>
                    <span class="material-icons-outlined">payments</span>
                    8. Fees & Payments
                </h2>
                <h3>8.1 Service Fees</h3>
                <p>Certain Services may require payment of fees. All fees are stated in U.S. dollars and are exclusive of applicable taxes.</p>
                
                <h3>8.2 Payment Terms</h3>
                <p>By using paid Services, you agree to:</p>
                <ul>
                    <li>Pay all fees when due</li>
                    <li>Provide valid payment information</li>
                    <li>Authorize us to charge your payment method</li>
                    <li>Pay any applicable taxes</li>
                </ul>
                
                <h3>8.3 Refund Policy</h3>
                <p>Refund policies vary by service. Please review specific refund terms before purchasing. Generally:</p>
                <ul>
                    <li>Subscription fees may be refundable within the first 30 days</li>
                    <li>Transaction fees for completed services are non-refundable</li>
                    <li>Refunds for technical issues are evaluated case-by-case</li>
                </ul>
                
                <div class="terms-highlight">
                    <p><strong>Note:</strong> Healthcare service fees (doctor consultations, procedures, etc.) are separate from platform fees and are governed by agreements between patients and healthcare providers.</p>
                </div>
            </div>

            <!-- Termination -->
            <div class="terms-section animate-fade-in-up" id="termination" style="animation-delay: 0.8s">
                <h2>
                    <span class="material-icons-outlined">cancel</span>
                    9. Termination
                </h2>
                <h3>9.1 Termination by User</h3>
                <p>You may terminate your account at any time by contacting customer support or using the account deletion feature in your settings.</p>
                
                <h3>9.2 Termination by CareSuite</h3>
                <p>We may suspend or terminate your access to the Services if:</p>
                <ol>
                    <li>You violate these Terms</li>
                    <li>You engage in fraudulent or illegal activities</li>
                    <li>Required by law or government request</li>
                    <li>You pose a security risk to the platform</li>
                    <li>You fail to pay fees when due</li>
                </ol>
                
                <h3>9.3 Effect of Termination</h3>
                <p>Upon termination:</p>
                <ul>
                    <li>Your right to use the Services immediately ceases</li>
                    <li>You must cease all use of the Services</li>
                    <li>We may delete your account and data (subject to legal requirements)</li>
                    <li>Outstanding fees become immediately due</li>
                </ul>
                
                <div class="warning-box">
                    <h4>Medical Records Retention</h4>
                    <p>Healthcare providers are responsible for maintaining medical records as required by law, even after termination of CareSuite services.</p>
                </div>
            </div>

            <!-- Disclaimer of Warranties -->
            <div class="terms-section animate-fade-in-up" id="disclaimer" style="animation-delay: 0.9s">
                <h2>
                    <span class="material-icons-outlined">warning</span>
                    10. Disclaimer of Warranties
                </h2>
                <h3>10.1 "As Is" Basis</h3>
                <p>The Services are provided on an "AS IS" and "AS AVAILABLE" basis. We disclaim all warranties, express or implied, including:</p>
                <ul>
                    <li>Warranties of merchantability</li>
                    <li>Warranties of fitness for a particular purpose</li>
                    <li>Warranties of non-infringement</li>
                    <li>Warranties arising from course of dealing or usage of trade</li>
                </ul>
                
                <h3>10.2 Specific Disclaimers</h3>
                <p>We do not warrant that:</p>
                <ol>
                    <li>The Services will be uninterrupted or error-free</li>
                    <li>Defects will be corrected</li>
                    <li>The Services are free of viruses or harmful components</li>
                    <li>The Services will meet your specific requirements</li>
                </ol>
                
                <div class="terms-highlight">
                    <p><strong>Healthcare Disclaimer:</strong> CareSuite does not provide medical services. We are a technology platform connecting patients with healthcare providers. We do not guarantee medical outcomes or the quality of healthcare services provided by third parties.</p>
                </div>
            </div>

            <!-- Limitation of Liability -->
            <div class="terms-section animate-fade-in-up" id="limitation" style="animation-delay: 1s">
                <h2>
                    <span class="material-icons-outlined">balance</span>
                    11. Limitation of Liability
                </h2>
                <h3>11.1 General Limitation</h3>
                <p>To the maximum extent permitted by law, CareSuite shall not be liable for:</p>
                <ul>
                    <li>Any indirect, incidental, special, consequential, or punitive damages</li>
                    <li>Loss of profits, revenue, data, or use</li>
                    <li>Costs of substitute goods or services</li>
                    <li>Damages related to unauthorized access or use</li>
                </ul>
                
                <h3>11.2 Total Liability</h3>
                <p>Our total liability for any claim arising from or relating to these Terms or the Services shall not exceed the greater of:</p>
                <ol>
                    <li>$100 USD</li>
                    <li>The amount you paid us for the Services in the 12 months preceding the claim</li>
                </ol>
                
                <h3>11.3 Exceptions</h3>
                <p>These limitations do not apply to:</p>
                <ul>
                    <li>Liability for death or personal injury caused by negligence</li>
                    <li>Liability for fraud or fraudulent misrepresentation</li>
                    <li>Any liability that cannot be excluded or limited by law</li>
                </ul>
            </div>

            <!-- Indemnification -->
            <div class="terms-section animate-fade-in-up" id="indemnification" style="animation-delay: 1.1s">
                <h2>
                    <span class="material-icons-outlined">shield</span>
                    12. Indemnification
                </h2>
                <p>You agree to indemnify, defend, and hold harmless CareSuite, its affiliates, officers, directors, employees, and agents from and against any and all claims, liabilities, damages, losses, costs, expenses, or fees (including reasonable attorneys' fees) arising from:</p>
                
                <ol>
                    <li>Your use of the Services</li>
                    <li>Your violation of these Terms</li>
                    <li>Your violation of any rights of a third party</li>
                    <li>Your provision of healthcare services (for healthcare providers)</li>
                    <li>Any content you submit to the Services</li>
                </ol>
                
                <p>We reserve the right to assume the exclusive defense and control of any matter subject to indemnification by you, in which case you agree to cooperate with our defense of such claims.</p>
            </div>

            <!-- Governing Law -->
            <div class="terms-section animate-fade-in-up" id="governing-law" style="animation-delay: 1.2s">
                <h2>
                    <span class="material-icons-outlined">gavel</span>
                    13. Governing Law & Dispute Resolution
                </h2>
                <h3>13.1 Governing Law</h3>
                <p>These Terms shall be governed by and construed in accordance with the laws of the State of California, without regard to its conflict of law principles.</p>
                
                <h3>13.2 Dispute Resolution</h3>
                <p>Any disputes arising from these Terms shall be resolved as follows:</p>
                <ol>
                    <li><strong>Negotiation:</strong> Parties agree to attempt to resolve disputes through good faith negotiation</li>
                    <li><strong>Mediation:</strong> If negotiation fails, parties agree to mediate before pursuing litigation</li>
                    <li><strong>Arbitration:</strong> Any unresolved disputes shall be settled by binding arbitration in San Francisco, California</li>
                </ol>
                
                <h3>13.3 Class Action Waiver</h3>
                <p>You agree to resolve disputes on an individual basis and waive any right to participate in class actions or class arbitrations.</p>
            </div>

            <!-- Changes to Terms -->
            <div class="terms-section animate-fade-in-up" id="changes" style="animation-delay: 1.3s">
                <h2>
                    <span class="material-icons-outlined">update</span>
                    14. Changes to Terms
                </h2>
                <h3>14.1 Modification Rights</h3>
                <p>We reserve the right to modify these Terms at any time. We will provide notice of material changes by:</p>
                <ul>
                    <li>Posting the updated Terms on our website</li>
                    <li>Sending email notifications to registered users</li>
                    <li>Displaying in-app notifications</li>
                </ul>
                
                <h3>14.2 Effective Date</h3>
                <p>Changes will become effective 30 days after posting, unless otherwise stated. For material changes, we may require affirmative acceptance.</p>
                
                <h3>14.3 Continued Use</h3>
                <p>Your continued use of the Services after changes become effective constitutes acceptance of the modified Terms. If you do not agree to the changes, you must stop using the Services.</p>
            </div>

            <!-- Contact Information -->
            <div class="terms-section animate-fade-in-up" id="contact" style="animation-delay: 1.4s">
                <h2>
                    <span class="material-icons-outlined">contact_mail</span>
                    15. Contact Information
                </h2>
                <p>If you have any questions about these Terms, please contact us:</p>
                
                <div class="info-box">
                    <span class="material-icons-outlined info-icon">mail</span>
                    <div class="info-content">
                        <h4>Legal Department</h4>
                        <p><strong>Email:</strong> legal@caresuite.com</p>
                        <p><strong>Address:</strong> 123 Healthcare Ave, San Francisco, CA 94107</p>
                        <p><strong>Phone:</strong> (555) 123-4567</p>
                    </div>
                </div>
                
                <p>For general inquiries or customer support, please visit our <a href="Contact_us.jsp" style="color: var(--primary);">Contact Us</a> page.</p>
            </div>

            <!-- Acceptance Box -->
            <div class="acceptance-box animate-fade-in-up" style="animation-delay: 1.5s">
                <h3>Acceptance of Terms</h3>
                <p>By using CareSuite services, you acknowledge that you have read, understood, and agree to be bound by these Terms of Service, including our Privacy Policy and any other referenced agreements.</p>
                <a href="signup.jsp" class="btn-accept">
                    <span class="material-icons-outlined">check</span>
                    I Accept & Continue
                </a>
            </div>

            <!-- Last Updated -->
            <div class="last-updated animate-fade-in-up" style="animation-delay: 1.6s">
                <p><strong>Last Updated:</strong> December 1, 2023</p>
                <p>These Terms of Service were last updated on the date indicated above. Please review this page periodically for any changes.</p>
                <p>Version: 2.1</p>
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
                    (currentPage === 'terms_of_service.jsp' && link.textContent.includes('Terms'))) {
                    link.classList.add('active');
                }
            });
            
            // Smooth scrolling for table of contents links
            document.querySelectorAll('.toc-item a').forEach(anchor => {
                anchor.addEventListener('click', function (e) {
                    e.preventDefault();
                    const targetId = this.getAttribute('href');
                    const targetElement = document.querySelector(targetId);
                    
                    if (targetElement) {
                        // Calculate offset for sticky header
                        const headerHeight = document.querySelector('.modern-header').offsetHeight;
                        const targetPosition = targetElement.offsetTop - headerHeight - 20;
                        
                        window.scrollTo({
                            top: targetPosition,
                            behavior: 'smooth'
                        });
                        
                        // Add highlight effect to target section
                        targetElement.style.backgroundColor = 'rgba(140, 179, 105, 0.1)';
                        targetElement.style.transition = 'background-color 0.3s ease';
                        
                        setTimeout(() => {
                            targetElement.style.backgroundColor = '';
                        }, 2000);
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

        // Terms sections animation on scroll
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
        
        // Observe terms sections
        document.querySelectorAll('.terms-section, .acceptance-box, .last-updated, .table-of-contents').forEach(el => {
            observer.observe(el);
        });

        // Add hover effect to terms sections
        const termsSections = document.querySelectorAll('.terms-section');
        termsSections.forEach(section => {
            section.addEventListener('mouseenter', () => {
                section.style.transform = 'translateY(-5px)';
            });
            
            section.addEventListener('mouseleave', () => {
                section.style.transform = 'translateY(0)';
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

        // Table of contents highlight on scroll
        const sections = document.querySelectorAll('.terms-section');
        const tocLinks = document.querySelectorAll('.toc-item a');
        
        function highlightTOCOnScroll() {
            let currentSection = '';
            
            sections.forEach(section => {
                const sectionTop = section.offsetTop;
                const sectionHeight = section.clientHeight;
                const headerHeight = document.querySelector('.modern-header').offsetHeight;
                
                if (window.scrollY >= (sectionTop - headerHeight - 100)) {
                    currentSection = section.getAttribute('id');
                }
            });
            
            tocLinks.forEach(link => {
                link.classList.remove('active');
                if (link.getAttribute('href') === `#${currentSection}`) {
                    link.classList.add('active');
                    link.style.color = 'var(--primary)';
                    link.style.fontWeight = '600';
                } else {
                    link.style.color = '';
                    link.style.fontWeight = '';
                }
            });
        }
        
        window.addEventListener('scroll', highlightTOCOnScroll);
    </script>
</body>
</html>