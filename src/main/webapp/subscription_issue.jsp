<!DOCTYPE html>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Service Temporarily Unavailable - CareSuite</title>
    <style>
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
            --shadow-color: rgba(140, 179, 105, 0.15);
            
            /* Animation Variables */
            --transition-speed: 0.3s;
            --transition-bounce: cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        body {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-hover) 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
            padding: 20px;
        }
        
        .container {
            max-width: 600px;
            width: 100%;
        }
        
        .card {
            background: var(--white);
            border-radius: 20px;
            padding: 40px;
            box-shadow: 0 20px 60px var(--shadow-color);
            text-align: center;
            animation: slideUp 0.5s var(--transition-bounce);
            border: 1px solid var(--border-light);
        }
        
        @keyframes slideUp {
            from {
                opacity: 0;
                transform: translateY(30px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }
        
        .icon {
            width: 100px;
            height: 100px;
            background: var(--surface-light);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 30px;
            font-size: 48px;
            color: var(--primary);
            border: 3px solid var(--primary);
            animation: pulse 2s infinite;
        }
        
        @keyframes pulse {
            0% {
                box-shadow: 0 0 0 0 rgba(140, 179, 105, 0.4);
            }
            70% {
                box-shadow: 0 0 0 15px rgba(140, 179, 105, 0);
            }
            100% {
                box-shadow: 0 0 0 0 rgba(140, 179, 105, 0);
            }
        }
        
        h1 {
            color: var(--text-light);
            font-size: 28px;
            margin-bottom: 20px;
            font-weight: 600;
        }
        
        .message {
            color: var(--text-gray-light);
            font-size: 18px;
            line-height: 1.6;
            margin-bottom: 30px;
            padding: 0 20px;
        }
        
        .hospital-info {
            background: var(--surface-light);
            border-radius: 12px;
            padding: 20px;
            margin: 25px 0;
            border-left: 4px solid var(--primary);
            transition: transform var(--transition-speed) ease;
        }
        
        .hospital-info:hover {
            transform: translateX(5px);
            box-shadow: 0 5px 15px var(--shadow-color);
        }
        
        .hospital-info p {
            color: var(--text-light);
            font-size: 16px;
            margin: 5px 0;
        }
        
        .hospital-info strong {
            color: var(--primary-hover);
            font-weight: 600;
        }
        
        .action-buttons {
            display: flex;
            gap: 15px;
            justify-content: center;
            margin-top: 30px;
            flex-wrap: wrap;
        }
        
        .btn {
            padding: 14px 30px;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all var(--transition-speed) var(--transition-bounce);
            text-decoration: none;
            display: inline-block;
            min-width: 160px;
        }
        
        .btn-primary {
            background: var(--primary);
            color: var(--white);
            box-shadow: 0 4px 12px rgba(140, 179, 105, 0.3);
        }
        
        .btn-primary:hover {
            background: var(--primary-hover);
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(140, 179, 105, 0.4);
        }
        
        .btn-primary:active {
            transform: translateY(0);
        }
        
        .btn-secondary {
            background: var(--surface-light);
            color: var(--text-light);
            border: 1px solid var(--border-light);
        }
        
        .btn-secondary:hover {
            background: var(--white);
            border-color: var(--primary);
            color: var(--primary);
            transform: translateY(-2px);
            box-shadow: 0 5px 15px var(--shadow-color);
        }
        
        .btn-secondary:active {
            transform: translateY(0);
        }
        
        .note {
            margin-top: 30px;
            padding-top: 20px;
            border-top: 1px solid var(--border-light);
            color: var(--text-gray-light);
            font-size: 14px;
        }
        
        .note a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
            transition: color var(--transition-speed) ease;
        }
        
        .note a:hover {
            color: var(--primary-hover);
            text-decoration: underline;
        }
        
        .role-badge {
            display: inline-block;
            background: var(--primary);
            color: var(--white);
            padding: 6px 20px;
            border-radius: 30px;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 20px;
            text-transform: capitalize;
            box-shadow: 0 2px 8px rgba(140, 179, 105, 0.3);
            animation: fadeIn 0.5s ease;
        }
        
        @keyframes fadeIn {
            from {
                opacity: 0;
                transform: scale(0.9);
            }
            to {
                opacity: 1;
                transform: scale(1);
            }
        }
        
        .icon-wrapper {
            position: relative;
            display: inline-block;
        }
        
        .pulse-ring {
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: rgba(140, 179, 105, 0.2);
            animation: ringPulse 2s infinite;
        }
        
        @keyframes ringPulse {
            0% {
                width: 100px;
                height: 100px;
                opacity: 1;
            }
            100% {
                width: 150px;
                height: 150px;
                opacity: 0;
            }
        }
        
        .contact-info {
            background: linear-gradient(135deg, var(--surface-light) 0%, var(--white) 100%);
            padding: 15px;
            border-radius: 10px;
            margin-top: 15px;
        }
        
        .contact-info p {
            color: var(--text-light);
            font-size: 14px;
        }
        
        .contact-info a {
            color: var(--primary);
            text-decoration: none;
            font-weight: 500;
        }
        
        .contact-info a:hover {
            text-decoration: underline;
        }
        
        @media (max-width: 480px) {
            .card {
                padding: 30px 20px;
            }
            
            h1 {
                font-size: 24px;
            }
            
            .message {
                font-size: 16px;
                padding: 0 10px;
            }
            
            .btn {
                width: 100%;
                min-width: auto;
            }
            
            .action-buttons {
                flex-direction: column;
                gap: 10px;
            }
            
            .role-badge {
                font-size: 12px;
                padding: 5px 15px;
            }
        }

        /* Loading animation for the icon */
        @keyframes spin {
            from {
                transform: rotate(0deg);
            }
            to {
                transform: rotate(360deg);
            }
        }

        .icon i {
            display: inline-block;
            animation: spin 10s linear infinite;
        }

        /* Smooth scrollbar */
        ::-webkit-scrollbar {
            width: 8px;
        }

        ::-webkit-scrollbar-track {
            background: var(--surface-light);
        }

        ::-webkit-scrollbar-thumb {
            background: var(--primary);
            border-radius: 4px;
        }

        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary-hover);
        }
    </style>
</head>
<body>
    <%
        String role = request.getParameter("role");
        String issue = request.getParameter("issue");
        String roleDisplay = "";
        boolean isHospitalAdmin = "hospital".equals(role);
        
        if (role != null) {
            switch(role) {
                case "doctor": roleDisplay = "Doctor"; break;
                case "nurse": roleDisplay = "Nurse"; break;
                case "receptionist": roleDisplay = "Receptionist"; break;
                case "pharmacist": roleDisplay = "Pharmacist"; break;
                case "laboratory": roleDisplay = "Laboratory Staff"; break;
                case "pharmacy_biller": roleDisplay = "Pharmacy Biller"; break;
                case "hospital": roleDisplay = "Hospital Administrator"; break;
                default: roleDisplay = role;
            }
        }
    %>
    
    <div class="container">
        <div class="card">
            <div class="icon-wrapper">
                <div class="pulse-ring"></div>
                <div class="icon">
                    <i>⏸️</i>
                </div>
            </div>
            
            <% if ("inactive".equals(issue)) { %>
                <h1>Service Temporarily Unavailable</h1>
                <div class="role-badge"><%= roleDisplay %></div>
                
                <div class="message">
                    The hospital's subscription is currently inactive or has expired.<br>
                    You cannot access the system at this moment.
                </div>
                
                <div class="hospital-info">
                    <p>Please contact your <strong>Hospital Administrator</strong> for assistance.</p>
                    <p>They need to renew the subscription to restore access for all staff members.</p>
                </div>
            <% } else { %>
                <h1>Access Restricted</h1>
                <div class="message">
                    Your account has been registered, but you don't have permission to access the system yet.
                </div>
                
                <div class="hospital-info">
                    <p>Please wait for <strong>administrator approval</strong> or contact your hospital admin.</p>
                </div>
            <% } %>
            
            <div class="action-buttons">
    <a href="login.jsp" class="btn btn-secondary">← Back to Login</a>

    <% if (isHospitalAdmin) { %>
        <a href="plans.jsp" class="btn btn-primary">Renew Now →</a>
    <% } else { %>
        <a href="contact_admin.jsp" class="btn btn-primary">Contact Admin →</a>
    <% } %>
</div>
            
            <div class="note">
                <p>Need immediate assistance?</p>
                <div class="contact-info">
                    <p>📧 <a href="mailto:support@caresuite.com">support@caresuite.com</a></p>
                    <p>📞 <a href="tel:+15551234567">+1 (555) 123-4567</a></p>
                </div>
                <p style="margin-top: 15px;">
                    <a href="support.jsp">Visit Support Center</a> | 
                    <a href="faq.jsp">FAQ</a>
                </p>
            </div>
        </div>
    </div>
</body>
</html>