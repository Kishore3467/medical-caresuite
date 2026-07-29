<%
    String registered = request.getParameter("registered");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
    <title>Hospital Management System Login</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&amp;display=swap" rel="stylesheet"/>
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet"/>
    <style>
        /* Base Styles */
        :root {
            --primary: #3BAAF9;
            --primary-hover: #2a9cf0;
            --background-light: #F9FAFB;
            --background-dark: #111827;
            --white: #ffffff;
            --gray-50: #F9FAFB;
            --gray-100: #F3F4F6;
            --gray-200: #E5E7EB;
            --gray-300: #D1D5DB;
            --gray-400: #9CA3AF;
            --gray-500: #6B7280;
            --gray-600: #4B5563;
            --gray-700: #374151;
            --gray-800: #1F2937;
            --gray-900: #111827;
            --accent-green: #9DB676;
            --accent-green-dark: #3f522e;
            --success: #10B981;
            --success-dark: #059669;
            --error: #EF4444;
            --error-dark: #DC2626;
            --warning: #F59E0B;
            --warning-dark: #D97706;
            --border-radius: 0.5rem;
            --shadow-soft: 0 10px 40px -10px rgba(0,0,0,0.08);
            --shadow-hover: 0 20px 40px -10px rgba(59, 170, 249, 0.3);
            --font-family: 'Inter', sans-serif;
            --anim-speed: 0.6s;
        }

        body.dark-mode {
            --background-light: var(--background-dark);
            --text-color: #ffffff;
            --card-bg: var(--gray-800);
            --input-bg: var(--gray-700);
            --border-color: var(--gray-600);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: var(--font-family);
            background-color: var(--background-light);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            overflow: hidden;
            transition: background-color 0.4s ease, color 0.4s ease;
            color: var(--gray-900);
        }

        body.dark-mode {
            color: var(--white);
        }

        /* Essential Keyframes */
        @keyframes fadeUp {
            0% { opacity: 0; transform: translateY(40px); }
            100% { opacity: 1; transform: translateY(0); }
        }

        @keyframes slideInLeft {
            0% { opacity: 0; transform: translateX(-50px) scale(0.95); }
            100% { opacity: 1; transform: translateX(0) scale(1); }
        }

        @keyframes blobBounce {
            0% { transform: scale(1) rotate(-5deg); }
            50% { transform: scale(1.05) rotate(-3deg) translateY(-20px); }
            100% { transform: scale(1) rotate(-5deg); }
        }

        @keyframes floatingImage {
            0% { transform: translateY(0px); filter: drop-shadow(0 20px 25px rgba(0,0,0,0.1)); }
            50% { transform: translateY(-15px); filter: drop-shadow(0 30px 30px rgba(0,0,0,0.15)); }
            100% { transform: translateY(0px); filter: drop-shadow(0 20px 25px rgba(0,0,0,0.1)); }
        }

        @keyframes inputFocus {
            0% { width: 0; opacity: 0; }
            100% { width: 100%; opacity: 1; }
        }

        @keyframes slideDownForm {
            0% { opacity: 0; transform: translateY(-20px); }
            100% { opacity: 1; transform: translateY(0); }
        }

        @keyframes popIn {
            0% { opacity: 0; transform: scale(0.8); }
            50% { transform: scale(1.05); }
            100% { opacity: 1; transform: scale(1); }
        }

        /* Curved Background with Blob Effect */
        .curved-bg {
            position: absolute;
            bottom: -30%;
            left: -10%;
            width: 120%;
            height: 70%;
            background: linear-gradient(135deg, var(--accent-green), #7a945c);
            border-radius: 40% 60% 70% 30% / 40% 50% 60% 50%;
            z-index: 0;
            animation: blobBounce 15s ease-in-out infinite alternate;
            opacity: 0.8;
            transition: all 0.5s ease;
        }

        body.dark-mode .curved-bg {
            background: linear-gradient(135deg, var(--accent-green-dark), #2c3a20);
            opacity: 0.6;
        }

        /* Theme Toggle */
        .theme-toggle {
            position: fixed;
            top: 30px;
            right: 30px;
            z-index: 50;
            animation: fadeUp 0.8s cubic-bezier(0.16, 1, 0.3, 1) forwards;
            animation-delay: 0.4s;
            opacity: 0;
        }

        .theme-toggle-btn {
            background: rgba(255, 255, 255, 0.9);
            backdrop-filter: blur(10px);
            border: 1px solid rgba(255,255,255,0.2);
            width: 50px;
            height: 50px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            color: var(--gray-800);
            font-size: 1.25rem;
        }

        body.dark-mode .theme-toggle-btn {
            background: rgba(31, 41, 55, 0.9);
            color: var(--warning);
            border-color: rgba(255,255,255,0.05);
        }

        .theme-toggle-btn:hover {
            transform: scale(1.15) rotate(15deg);
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
        }

        /* Main Container */
        .container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
            padding: 0 2rem;
            position: relative;
            z-index: 10;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            gap: 4rem;
            height: 100%;
            padding: 2.5rem 0;
        }

        @media (min-width: 860px) {
            .container {
                flex-direction: row;
                gap: 5rem;
            }
        }

        /* Image Section */
        .image-section {
            display: none;
            width: 100%;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            opacity: 0;
            animation: slideInLeft var(--anim-speed) ease-out forwards;
            animation-delay: 0.1s;
        }

        @media (min-width: 860px) {
            .image-section {
                display: flex;
                width: 50%;
            }
        }

        .login-image {
            width: 100%;
            max-width: 550px;
            object-fit: contain;
            animation: floatingImage 6s ease-in-out infinite;
            border-radius: 1rem;
            transition: transform 0.3s ease;
        }

        /* Login Form Section */
        .form-section {
            width: 100%;
            opacity: 0;
            animation: fadeUp var(--anim-speed) cubic-bezier(0.16, 1, 0.3, 1) forwards;
            animation-delay: 0.2s;
        }

        @media (min-width: 860px) {
            .form-section {
                width: 45%;
                max-width: 450px;
            }
        }

        .login-card {
            background: rgba(255, 255, 255, 0.85);
            backdrop-filter: blur(20px);
            border: 1px solid rgba(255, 255, 255, 0.6);
            border-radius: 1.5rem;
            box-shadow: var(--shadow-soft);
            padding: 2.5rem;
            transition: all 0.4s ease;
            position: relative;
            overflow: hidden;
        }

        .login-card:hover {
            box-shadow: 0 20px 50px -10px rgba(0,0,0,0.1);
            transform: translateY(-5px);
        }

        body.dark-mode .login-card {
            background: rgba(31, 41, 55, 0.85);
            border: 1px solid rgba(255, 255, 255, 0.05);
            box-shadow: 0 20px 40px rgba(0,0,0,0.3);
        }

        /* Header */
        .login-header {
            text-align: center;
            margin-bottom: 2.5rem;
            position: relative;
        }

        .login-logo {
            width: 80px;
            height: 80px;
            object-fit: contain;
            margin: 0 auto 1rem;
            display: block;
            border-radius: 1rem;
            animation: popIn 0.5s cubic-bezier(0.175, 0.885, 0.32, 1.275) 0.1s both;
            transition: transform 0.3s ease;
        }

        .login-logo:hover {
            transform: scale(1.08) rotate(-3deg);
        }

        body.dark-mode .login-logo {
            filter: brightness(0.9) drop-shadow(0 0 8px rgba(96, 165, 250, 0.4));
        }

        .login-title {
            font-size: 2rem;
            font-weight: 800;
            color: var(--gray-900);
            margin-bottom: 0.5rem;
            line-height: 1.2;
            letter-spacing: -0.5px;
            background: #2E7D32;
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            background-clip: text;
        }

        body.dark-mode .login-title {
            background: linear-gradient(135deg, #60A5FA, #A78BFA);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .login-subtitle {
            font-size: 0.95rem;
            color: var(--gray-500);
            font-weight: 500;
        }

        body.dark-mode .login-subtitle {
            color: var(--gray-400);
        }

        /* Success & Error Messages */
        .success-message, .server-error {
            margin-bottom: 1.5rem;
            padding: 1rem;
            border-radius: 0.75rem;
            animation: popIn 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275) forwards;
            display: flex;
            align-items: center;
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.05);
        }

        .success-message {
            background-color: #F0FDF4;
            border: 1px solid #BBF7D0;
        }

        body.dark-mode .success-message {
            background-color: rgba(16, 185, 129, 0.1);
            border-color: rgba(16, 185, 129, 0.3);
        }

        .server-error {
            background-color: #FEF2F2;
            border: 1px solid #FECACA;
        }

        body.dark-mode .server-error {
            background-color: rgba(239, 68, 68, 0.1);
            border-color: rgba(239, 68, 68, 0.3);
        }

        .success-icon { color: var(--success); font-size: 1.25rem; margin-right: 0.75rem; }
        .error-icon { color: var(--error); font-size: 1.25rem; margin-right: 0.75rem; }
        
        .success-text { color: #166534; font-size: 0.9rem; font-weight: 600; }
        body.dark-mode .success-text { color: #A7F3D0; }
        
        .error-text { color: #991B1B; font-size: 0.9rem; font-weight: 600; }
        body.dark-mode .error-text { color: #FCA5A5; }

        /* Form Elements */
        .form-group {
            margin-bottom: 1.5rem;
            position: relative;
            transform-origin: top;
            animation: slideDownForm 0.4s ease-out backwards;
        }
        
        .form-group:nth-child(1) { animation-delay: 0.3s; }
        .form-group:nth-child(2) { animation-delay: 0.4s; }
        .form-options { animation: slideDownForm 0.4s ease-out backwards; animation-delay: 0.5s; }

        .form-label {
            display: block;
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--gray-700);
            margin-bottom: 0.5rem;
            transition: color 0.3s ease;
        }

        body.dark-mode .form-label {
            color: var(--gray-300);
        }

        .input-wrapper {
            position: relative;
            z-index: 1;
        }

        .form-input {
            width: 100%;
            padding: 0.875rem 1.25rem;
            border-radius: 0.75rem;
            background-color: var(--gray-50);
            border: 2px solid transparent;
            color: var(--gray-900);
            font-size: 1rem;
            transition: all 0.3s cubic-bezier(0.16, 1, 0.3, 1);
            box-shadow: inset 0 2px 4px rgba(0,0,0,0.02);
        }

        body.dark-mode .form-input {
            background-color: rgba(17, 24, 39, 0.6);
            color: var(--white);
            box-shadow: inset 0 2px 4px rgba(0,0,0,0.1);
        }

        /* Animated focus border */
        .input-focus-border {
            position: absolute;
            bottom: 0px;
            left: 50%;
            height: 2px;
            width: 0;
            background: #2E7D32;
            transition: all 0.4s cubic-bezier(0.16, 1, 0.3, 1);
            transform: translateX(-50%);
            border-radius: 0 0 0.75rem 0.75rem;
            z-index: 10;
        }

        .form-input:focus {
            outline: none;
            background-color: var(--white);
            box-shadow: 0 4px 15px rgba(59, 170, 249, 0.1);
            border-color: rgba(59, 170, 249, 0.2);
            transform: translateY(-2px);
        }

        body.dark-mode .form-input:focus {
            background-color: var(--gray-800);
            border-color: rgba(59, 170, 249, 0.3);
            box-shadow: 0 4px 15px rgba(0, 0, 0, 0.3);
        }

        .form-input:focus ~ .input-focus-border {
            width: 90%;
            height: 3px;
            bottom: 1px;
        }

        .password-container {
            position: relative;
        }

        .password-toggle {
            position: absolute;
            right: 15px;
            top: 50%;
            transform: translateY(-50%);
            background: transparent;
            border: none;
            cursor: pointer;
            color: var(--gray-500);
            padding: 0.25rem;
            transition: all 0.2s ease;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            width: 30px;
            height: 30px;
        }

        .password-toggle:hover {
            color: var(--primary);
            background: rgba(59, 170, 249, 0.1);
        }

        body.dark-mode .password-toggle:hover {
            background: rgba(255, 255, 255, 0.1);
        }

        .error-message {
            color: var(--error);
            font-size: 0.8rem;
            font-weight: 500;
            margin-top: 0.35rem;
            display: none;
            animation: slideDownForm 0.3s ease forwards;
        }

        /* Checkbox and Forgot Password */
        .form-options {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 2rem;
        }

        .checkbox-container {
            display: flex;
            align-items: center;
            cursor: pointer;
        }

        .checkbox-input {
            position: absolute;
            opacity: 0;
            cursor: pointer;
            height: 0;
            width: 0;
        }

        .checkmark {
            height: 1.25rem;
            width: 1.25rem;
            background-color: var(--gray-100);
            border: 1px solid var(--gray-300);
            border-radius: 0.35rem;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
            position: relative;
        }

        body.dark-mode .checkmark {
            background-color: var(--gray-700);
            border-color: var(--gray-600);
        }

        .checkbox-container:hover .input-wrapper input ~ .checkmark {
            border-color: var(--primary);
        }

        .checkbox-input:checked ~ .checkmark {
            background-color: var(--primary);
            border-color: var(--primary);
            animation: popIn 0.3s ease;
        }

        .checkmark:after {
            content: "\f00c";
            font-family: "Font Awesome 6 Free";
            font-weight: 900;
            color: white;
            font-size: 0.7rem;
            position: absolute;
            opacity: 0;
            transform: scale(0);
            transition: all 0.2s ease;
        }

        .checkbox-input:checked ~ .checkmark:after {
            opacity: 1;
            transform: scale(1);
        }

        .checkbox-label {
            margin-left: 0.6rem;
            font-size: 0.875rem;
            font-weight: 500;
            color: var(--gray-700);
            transition: color 0.2s;
        }

        body.dark-mode .checkbox-label {
            color: var(--gray-300);
        }

        .forgot-link {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--primary);
            text-decoration: none;
            transition: all 0.3s ease;
            position: relative;
        }

        .forgot-link::after {
            content: '';
            position: absolute;
            width: 0;
            height: 2px;
            bottom: -2px;
            left: 0;
            background-color: var(--primary);
            transition: width 0.3s ease;
        }

        .forgot-link:hover::after {
            width: 100%;
        }

        /* Login Button */
        .login-button {
            width: 100%;
            background: #2E7D32;
            color: var(--white);
            font-weight: 700;
            font-size: 1.05rem;
            padding: 0.875rem 1rem;
            border-radius: 0.75rem;
            border: none;
            cursor: pointer;
            box-shadow: 0 4px 15px rgba(59, 170, 249, 0.3);
            transition: all 0.3s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 54px;
            position: relative;
            overflow: hidden;
            animation: slideDownForm 0.4s ease-out backwards;
            animation-delay: 0.6s;
        }

        .login-button::before {
            content: '';
            position: absolute;
            top: 0;
            left: -100%;
            width: 100%;
            height: 100%;
            background: linear-gradient(90deg, transparent, rgba(255,255,255,0.2), transparent);
            transition: left 0.5s ease;
        }

        .login-button:hover {
            transform: translateY(-3px);
            box-shadow: var(--shadow-hover);
            background: linear-gradient(135deg, #2a9cf0, #1D4ED8);
        }

        .login-button:hover::before {
            left: 100%;
        }

        .login-button:active {
            transform: scale(0.96);
        }

        .login-button:disabled {
            opacity: 0.7;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        .button-text {
            margin-right: 0.5rem;
            transition: opacity 0.2s;
        }

        /* Divider */
        .divider {
            position: relative;
            margin: 2rem 0;
            text-align: center;
            animation: fadeUp 0.4s ease-out backwards;
            animation-delay: 0.7s;
        }

        .divider-line {
            position: absolute;
            top: 50%;
            left: 0;
            right: 0;
            height: 1px;
            background: linear-gradient(90deg, transparent, var(--gray-300), transparent);
        }

        body.dark-mode .divider-line {
            background: linear-gradient(90deg, transparent, var(--gray-600), transparent);
        }

        .divider-text {
            position: relative;
            display: inline-block;
            padding: 0 1rem;
            background-color: var(--white);
            color: var(--gray-500);
            font-size: 0.8rem;
            font-weight: 500;
            border-radius: 1rem;
            transition: background-color 0.4s ease;
        }

        body.dark-mode .divider-text {
            background-color: var(--gray-800);
            color: var(--gray-400);
        }

        /* Request Access Link */
        .request-access {
            text-align: center;
            font-size: 0.95rem;
            font-weight: 500;
            color: var(--gray-600);
            animation: fadeUp 0.4s ease-out backwards;
            animation-delay: 0.8s;
        }

        body.dark-mode .request-access {
            color: var(--gray-400);
        }

        .request-link {
            color: var(--primary);
            font-weight: 700;
            text-decoration: none;
            transition: all 0.3s ease;
            position: relative;
            padding: 0.2rem 0.5rem;
            border-radius: 0.25rem;
        }

        .request-link:hover {
            color: #ffffff;
            background-color: var(--primary);
            box-shadow: 0 4px 10px rgba(59, 170, 249, 0.4);
        }

        /* Toast Notification */
        .toast {
            position: fixed;
            bottom: 30px;
            left: 50%;
            transform: translateX(-50%) translateY(100px);
            padding: 1rem 1.5rem;
            border-radius: 2rem;
            box-shadow: 0 10px 30px rgba(0,0,0,0.15);
            z-index: 9999;
            transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.275);
            max-width: 400px;
            display: flex;
            align-items: center;
            gap: 0.75rem;
            color: var(--white);
            font-weight: 600;
            opacity: 0;
            backdrop-filter: blur(10px);
        }

        .toast.show {
            transform: translateX(-50%) translateY(0);
            opacity: 1;
        }

        .toast-success { background: rgba(16, 185, 129, 0.9); border: 1px solid var(--success-dark); }
        .toast-error { background: rgba(239, 68, 68, 0.9); border: 1px solid var(--error-dark); }
        .toast-warning { background: rgba(245, 158, 11, 0.9); border: 1px solid var(--warning-dark); }
        .toast-info { background: rgba(59, 170, 249, 0.9); border: 1px solid var(--primary-hover); }

        /* Loading Spinner */
        .spinner {
            border: 3px solid rgba(255, 255, 255, 0.3);
            border-top: 3px solid white;
            border-radius: 50%;
            width: 20px;
            height: 20px;
            animation: spin 0.8s linear infinite;
            display: inline-block;
            margin-left: 0.5rem;
        }

        .hidden { display: none !important; }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }
        
    </style>
</head>
<body>
    <!-- Theme Toggle -->
    <div class="theme-toggle">
        <button class="theme-toggle-btn" id="themeToggle" aria-label="Toggle theme">
            <i class="fas fa-moon"></i>
        </button>
    </div>
    
    <div id="toast" class="toast"></div>
    <div class="curved-bg"></div>
    
    <div class="container">
        <!-- Image Section with Float Anim -->
        <div class="image-section">
            <!-- Used placehold.co directly to ensure it works properly -->
            <img alt="Medical Illustration" 
                 class="login-image" 
                 src="uploads/login.png" />
        </div>
        
        <!-- Form Section -->
        <div class="form-section">
            <div class="login-card">
                <div class="login-header">
                    <img src="uploads/caresuite_logo.png"
                         alt="CareSuite Logo"
                         class="login-logo"
                         onerror="this.style.display='none'"/>
                    <h1 class="login-title">CareSuite</h1>
                    <p class="login-subtitle">Secure Access Portal</p>
                </div>
                
                <% if ("true".equals(registered)) { %>
                <div id="successMessage" class="success-message">
                    <i class="fas fa-check-circle success-icon"></i>
                    <span class="success-text">Registration successful! Please login.</span>
                </div>
                <script>
                    setTimeout(() => {
                        const successMsg = document.getElementById('successMessage');
                        if (successMsg) {
                            successMsg.style.transition = "all 0.4s ease";
                            successMsg.style.opacity = '0';
                            successMsg.style.transform = 'scale(0.9)';
                            setTimeout(() => successMsg.style.display = 'none', 400);
                        }
                    }, 5000);
                </script>
                <% } %>
                
                <% 
                    String error = request.getParameter("error");
                    if (error != null) {
                        String errorMessage = "";
                        switch (error) {
                            case "Invalid email or password": errorMessage = "Invalid email or password. Please try again."; break;
                            case "Invalid role": errorMessage = "Invalid user role. Please contact administrator."; break;
                            case "Server error": errorMessage = "Server error. Please try again later."; break;
                            case "lab_not_assigned": errorMessage = "Laboratory staff not assigned to any hospital."; break;
                            default: errorMessage = "Login failed. Please try again.";
                        }
                %>
                <div id="serverError" class="server-error">
                    <i class="fas fa-exclamation-circle error-icon"></i>
                    <span class="error-text"><%= errorMessage %></span>
                </div>
                <script>
                    setTimeout(() => {
                        const serverError = document.getElementById('serverError');
                        if (serverError) {
                            serverError.style.transition = "all 0.4s ease";
                            serverError.style.opacity = '0';
                            serverError.style.transform = 'scale(0.9)';
                            setTimeout(() => serverError.style.display = 'none', 400);
                        }
                    }, 5000);
                </script>
                <% } %>
                
                <form id="loginForm" action="LoginServlet" method="POST">
                    <div class="form-group">
                        <label class="form-label" for="email">Email Address</label>
                        <div class="input-wrapper">
                            <input class="form-input" id="email" name="email" placeholder="name@example.com" type="email" required
                                   value="<%= request.getParameter("email") != null ? request.getParameter("email") : "" %>"/>
                            <div class="input-focus-border"></div>
                        </div>
                        <div class="error-message" id="emailError"></div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label" for="password">Password</label>
                        <div class="input-wrapper password-container">
                            <input class="form-input" id="password" name="password" placeholder="Enter your password" type="password" required/>
                            <div class="input-focus-border"></div>
                            <button type="button" class="password-toggle" id="togglePassword">
                                <i class="fas fa-eye"></i>
                            </button>
                        </div>
                        <div class="error-message" id="passwordError"></div>
                    </div>
                    
                    <div class="form-options">
                        <label class="checkbox-container">
                            <input class="checkbox-input" id="remember-me" name="remember-me" type="checkbox">
                            <div class="checkmark"></div>
                            <span class="checkbox-label">Remember me</span>
                        </label>
                        <a href="#" class="forgot-link" id="forgotPassword">Forgot password?</a>
                    </div>
                    
                    <button class="login-button" type="submit" id="loginBtn">
                        <span class="button-text" id="btnText">Login to System</span>
                        <div class="spinner hidden" id="loginSpinner"></div>
                    </button>
                </form>
                
                <div class="divider">
                    <div class="divider-line"></div>
                    <div class="divider-text">or</div>
                </div>
                
                <div class="request-access">
                    Don't have an account? 
                    <a class="request-link" href="signup.jsp">Register Now</a>
                </div>
            </div>
        </div>
    </div>

    <script>
        const loginForm = document.getElementById('loginForm');
        const emailInput = document.getElementById('email');
        const passwordInput = document.getElementById('password');
        const loginBtn = document.getElementById('loginBtn');
        const btnText = document.getElementById('btnText');
        const loginSpinner = document.getElementById('loginSpinner');
        const togglePassword = document.getElementById('togglePassword');
        const themeToggle = document.getElementById('themeToggle');
        const toast = document.getElementById('toast');
        const forgotPassword = document.getElementById('forgotPassword');
        const emailError = document.getElementById('emailError');
        const passwordError = document.getElementById('passwordError');

        // Theme initialization
        const savedTheme = localStorage.getItem('theme');
        if (savedTheme === 'dark') {
            document.documentElement.classList.add('dark-mode');
            themeToggle.querySelector('i').className = 'fas fa-sun';
        }

        // Theme Toggle with smooth rotation transition
        themeToggle.addEventListener('click', function() {
            const html = document.documentElement;
            const icon = this.querySelector('i');
            
            icon.style.transform = 'rotate(-180deg)';
            icon.style.opacity = '0';
            
            setTimeout(() => {
                if (html.classList.contains('dark-mode')) {
                    html.classList.remove('dark-mode');
                    icon.className = 'fas fa-moon';
                    localStorage.setItem('theme', 'light');
                    showToast('Light mode activated', 'info');
                } else {
                    html.classList.add('dark-mode');
                    icon.className = 'fas fa-sun';
                    localStorage.setItem('theme', 'dark');
                    showToast('Dark mode activated', 'info');
                }
                icon.style.transform = 'rotate(0deg)';
                icon.style.opacity = '1';
                icon.style.transition = 'all 0.3s ease';
            }, 200);
        });

        // Password visibility
        togglePassword.addEventListener('click', function() {
            const type = passwordInput.getAttribute('type') === 'password' ? 'text' : 'password';
            passwordInput.setAttribute('type', type);
            const icon = this.querySelector('i');
            
            // Pop animation on icon
            icon.style.transform = 'scale(0)';
            setTimeout(() => {
                icon.className = type === 'password' ? 'fas fa-eye' : 'fas fa-eye-slash';
                icon.style.transform = 'scale(1)';
            }, 150);
        });

        function showToast(message, type = 'info') {
            const icons = {
                success: 'fas fa-check-circle',
                error: 'fas fa-exclamation-circle',
                warning: 'fas fa-exclamation-triangle',
                info: 'fas fa-info-circle'
            };
            
            toast.innerHTML = `<i class="${icons[type]}"></i><span>${message}</span>`;
            
            // Reset state
            toast.className = `toast toast-${type}`;
            void toast.offsetWidth; // trigger reflow
            toast.classList.add('show');
            
            setTimeout(() => toast.classList.remove('show'), 3000);
        }

        function validateEmail(email) {
            return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email);
        }

        function showError(input, errorElement, message) {
            input.style.borderColor = 'var(--error)';
            errorElement.textContent = message;
            errorElement.style.display = 'block';
            
            // Shake animation
            input.parentElement.animate([
                { transform: 'translateX(0)' },
                { transform: 'translateX(-5px)' },
                { transform: 'translateX(5px)' },
                { transform: 'translateX(0)' }
            ], { duration: 300, iterations: 1 });
        }

        function hideError(input, errorElement) {
            input.style.borderColor = '';
            errorElement.style.display = 'none';
        }

        emailInput.addEventListener('input', function() {
            if (this.value.trim() === '') hideError(this, emailError);
            else if (!validateEmail(this.value)) showError(this, emailError, 'Valid email required');
            else hideError(this, emailError);
        });

        loginForm.addEventListener('submit', function(e) {
            const email = emailInput.value.trim();
            if (!validateEmail(email)) {
                e.preventDefault();
                showError(emailInput, emailError, 'Valid email required');
                showToast('Please fix the errors in the form', 'error');
                return;
            }
            
            loginBtn.disabled = true;
            btnText.textContent = 'Authenticating...';
            loginSpinner.classList.remove('hidden');
            
            // Add a scaling effect to button during loading
            loginBtn.style.transform = 'scale(0.98)';
            
            setTimeout(() => {
                loginBtn.disabled = false;
                btnText.textContent = 'Login to System';
                loginSpinner.classList.add('hidden');
                loginBtn.style.transform = 'none';
            }, 5000);
        });

        forgotPassword.addEventListener('click', function(e) {
            e.preventDefault();
            const email = emailInput.value.trim();
            if (!email || !validateEmail(email)) {
                showToast('Please enter your email address first', 'warning');
                emailInput.focus();
                return;
            }
            showToast(`Reset link sent to ${email}`, 'success');
        });

        // Quick testing feature
        document.addEventListener('DOMContentLoaded', function() {
            if ("<%= registered %>" === "true" && window.history.replaceState) {
                const newUrl = window.location.pathname + window.location.search.replace(/[?&]registered=true/, '').replace(/^&/, '?');
                window.history.replaceState({}, document.title, newUrl);
            }
        });
    </script>
</body>
</html>