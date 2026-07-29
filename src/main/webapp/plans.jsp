<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Caresuite · unified care plans</title>

    <!-- Bootstrap + Fonts + Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="icon" href="uploads/Caresuite-icon.png" type="image/x-icon">

    <style>
        :root {
            --primary: #8CB369;
            --primary-hover: #5B8C5A;
            --background-light: #FFFFFF;
            --surface-light: #F9FAFB;
            --text-light: #111827;
            --text-gray-light: #6B7280;
            --border-light: #E5E7EB;
            --white: #FFFFFF;
            --shadow-color: rgba(0, 0, 0, 0.1);
            
            --transition-speed: 0.3s;
            --transition-bounce: cubic-bezier(0.175, 0.885, 0.32, 1.275);
        }

        * { font-family: 'Inter', sans-serif; }

        body {
            background-color: var(--surface-light);
            color: var(--text-light);
            margin: 0;
            min-height: 100vh;
        }

        .med-navbar {
            background: var(--background-light);
            border-bottom: 1px solid var(--border-light);
            box-shadow: 0 2px 20px var(--shadow-color);
            padding: 0.9rem 2rem;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            position: sticky;
            top: 0;
            z-index: 1000;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 800;
            font-size: 1.9rem;
            color: var(--primary);
            letter-spacing: -0.5px;
        }
        .brand i { color: var(--primary); font-size: 2.2rem; }

        .nav-profile {
            width: 42px; height: 42px;
            background: var(--surface-light);
            border-radius: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border: 1px solid var(--border-light);
            color: var(--primary);
        }

        .main-container {
            max-width: 1300px;
            margin: 2.5rem auto;
            padding: 20px 25px;
        }

        h1 {
            text-align: center;
            font-weight: 800;
            font-size: 2.8rem;
            color: var(--text-light);
            margin-bottom: 0.2rem;
        }
        h1 span { color: var(--primary); }

        .subtitle {
            text-align: center;
            color: var(--text-gray-light);
            font-size: 1.2rem;
            max-width: 800px;
            margin: 0 auto 2.8rem auto;
            border-bottom: 2px dashed var(--border-light);
            padding-bottom: 1.3rem;
        }
        .subtitle strong {
            background: #e8f3e0;
            color: var(--primary-hover);
            padding: 0.2rem 1rem;
            border-radius: 30px;
            font-weight: 700;
        }

        .plans-grid {
            display: flex;
            flex-wrap: wrap;
            justify-content: center;
            gap: 30px;
            margin-bottom: 45px;
        }

        .plan-card {
            background: var(--white);
            border-radius: 28px;
            width: 340px;
            box-shadow: 0 20px 35px -8px var(--shadow-color);
            transition: all var(--transition-speed) var(--transition-bounce);
            display: flex;
            flex-direction: column;
            border: 1px solid var(--border-light);
            position: relative;
            overflow: hidden;
        }
        .plan-card:hover {
            transform: translateY(-8px);
            box-shadow: 0 28px 45px -8px var(--primary);
            border-color: var(--primary);
        }

        .card-badge {
            position: absolute;
            top: 20px;
            right: -38px;
            background: var(--primary);
            color: white;
            font-weight: 600;
            font-size: 0.85rem;
            padding: 8px 40px;
            transform: rotate(45deg);
            box-shadow: 0 5px 15px var(--primary);
            z-index: 10;
        }

        .plan-header {
            padding: 28px 20px 15px 20px;
            text-align: center;
            background: var(--surface-light);
            border-bottom: 1px solid var(--border-light);
        }
        .plan-header h2 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--text-light);
        }
        .price {
            font-size: 2.8rem;
            font-weight: 800;
            color: var(--primary);
            line-height: 1.2;
        }
        .price small {
            font-size: 1rem;
            font-weight: 500;
            color: var(--text-gray-light);
        }
        .duration-pill {
            background: var(--surface-light);
            border: 1px solid var(--border-light);
            color: var(--primary-hover);
            padding: 5px 16px;
            border-radius: 40px;
            font-weight: 600;
            font-size: 0.95rem;
            display: inline-block;
            margin: 8px 0 5px;
        }

        .feature-section {
            padding: 25px 25px 15px 25px;
            flex-grow: 1;
        }
        .feature-section h3 {
            font-size: 1.1rem;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--primary);
            margin-bottom: 20px;
            border-left: 4px solid var(--primary);
            padding-left: 15px;
        }
        .feature-list {
            list-style: none;
            padding: 0;
            margin: 0;
        }
        .feature-list li {
            padding: 10px 0;
            border-bottom: 1px dashed var(--border-light);
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 500;
            color: var(--text-light);
        }
        .feature-list li:last-child { border-bottom: none; }
        .feature-icon {
            width: 24px;
            color: var(--primary);
            font-size: 1.2rem;
        }

        .card-footer-btn {
            padding: 0 25px 25px 25px;
            text-align: center;
        }
        
        .paypal-button-container {
            margin: 10px 0;
            min-height: 45px;
        }

        .time-note {
            margin-top: 12px;
            color: var(--text-gray-light);
            font-size: 0.95rem;
            background: var(--surface-light);
            padding: 6px 12px;
            border-radius: 30px;
        }
        
        .guarantee-badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            background: var(--surface-light);
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 0.8rem;
            margin-top: 10px;
            color: var(--text-gray-light);
        }
        .guarantee-icon {
            color: var(--primary);
        }

        .trust-strip {
            background: var(--white);
            border-radius: 60px;
            padding: 0.8rem 2rem;
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            justify-content: center;
            gap: 35px;
            margin: 30px 0 20px;
            border: 1px solid var(--border-light);
            box-shadow: 0 5px 15px var(--shadow-color);
            color: var(--text-gray-light);
            font-weight: 500;
        }

        .comparison-panel {
            background: var(--white);
            border-radius: 32px;
            padding: 30px;
            box-shadow: 0 20px 40px var(--shadow-color);
            margin-top: 45px;
            border: 1px solid var(--border-light);
        }
        .comparison-panel h3 {
            font-weight: 700;
            color: var(--text-light);
            margin-bottom: 25px;
            font-size: 2rem;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            text-align: center;
        }
        th {
            background: var(--surface-light);
            padding: 16px 12px;
            font-size: 1.1rem;
            color: var(--text-light);
            border-bottom: 2px solid var(--border-light);
        }
        td {
            padding: 14px 8px;
            border-bottom: 1px solid var(--border-light);
        }
        .feature-row {
            text-align: left;
            font-weight: 600;
            color: var(--text-light);
        }
        .check {
            color: var(--primary);
            font-size: 1.5rem;
        }
        .duration-chip {
            background: var(--surface-light);
            font-weight: 600;
            padding: 5px 18px;
            border-radius: 40px;
            color: var(--primary-hover);
            border: 1px solid var(--border-light);
            font-size: 0.9rem;
        }

        .testimonials {
            margin-top: 50px;
            display: flex;
            gap: 20px;
            flex-wrap: wrap;
            justify-content: center;
        }
        .testi-card {
            background: var(--white);
            border-radius: 20px;
            padding: 20px 25px;
            max-width: 280px;
            border-left: 5px solid var(--primary);
            box-shadow: 0 5px 15px var(--shadow-color);
        }
        
        .security-note {
            text-align: center;
            margin-top: 30px;
            color: var(--text-gray-light);
            font-size: 0.9rem;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        .security-icon {
            color: var(--primary);
            font-size: 1.2rem;
        }
        
        .payment-methods {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin-top: 15px;
        }
        .payment-method {
            width: 50px;
            height: 30px;
            background: var(--surface-light);
            border-radius: 4px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: bold;
            color: var(--text-gray-light);
            border: 1px solid var(--border-light);
        }

        /* Success Screen Styles */
        .success-overlay {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 9999;
            backdrop-filter: blur(5px);
        }
        
        .success-modal {
            background: var(--white);
            border-radius: 32px;
            padding: 40px;
            max-width: 450px;
            text-align: center;
            box-shadow: 0 30px 60px rgba(0, 0, 0, 0.3);
            animation: slideIn 0.5s var(--transition-bounce);
        }
        
        @keyframes slideIn {
            from {
                transform: translateY(-50px);
                opacity: 0;
            }
            to {
                transform: translateY(0);
                opacity: 1;
            }
        }
        
        .success-icon {
            width: 100px;
            height: 100px;
            background: #4BB543;
            color: white;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 3rem;
            margin: 0 auto 25px;
            box-shadow: 0 10px 30px rgba(75, 181, 67, 0.3);
        }
        
        .success-modal h2 {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-light);
            margin-bottom: 15px;
        }
        
        .success-modal p {
            color: var(--text-gray-light);
            font-size: 1.1rem;
            margin-bottom: 25px;
        }
        
        .subscription-details {
            background: var(--surface-light);
            border-radius: 20px;
            padding: 20px;
            margin: 20px 0;
            border: 1px solid var(--border-light);
        }
        
        .detail-row {
            display: flex;
            justify-content: space-between;
            padding: 10px 0;
            border-bottom: 1px dashed var(--border-light);
        }
        
        .detail-row:last-child {
            border-bottom: none;
        }
        
        .detail-label {
            font-weight: 600;
            color: var(--text-gray-light);
        }
        
        .detail-value {
            font-weight: 700;
            color: var(--primary);
        }
        
        .btn-success {
            background: var(--primary);
            border: none;
            color: white;
            font-weight: 700;
            padding: 15px 30px;
            border-radius: 60px;
            font-size: 1.2rem;
            box-shadow: 0 10px 15px -5px var(--primary);
            transition: var(--transition-speed);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            cursor: pointer;
            border: none;
            margin-top: 10px;
        }
        
        .btn-success:hover {
            background: var(--primary-hover);
            transform: scale(1.02);
        }

        @media (max-width: 700px) {
            .plans-grid { flex-direction: column; align-items: center; }
        }
    </style>
</head>
<body>

    <nav class="med-navbar">
        <div class="brand">
            <i class="fas fa-heartbeat"></i> Care<span style="color: var(--primary);">Suite</span>
        </div>
        <div style="display: flex; gap: 25px; align-items: center;">
            <i class="fas fa-bars" style="color: var(--primary); font-size: 1.6rem; opacity: 0.8;"></i>
            <div class="nav-profile">
                <i class="fas fa-user-md" style="color: var(--primary);"></i>
            </div>
        </div>
    </nav>

    <div class="main-container">
        <h1><span>one</span> feature set · <span>three</span> time frames</h1>
        <div class="subtitle">
            <i class="fas fa-check-circle" style="color: var(--primary);"></i> 
            <strong>every Caresuite plan includes ALL professional tools</strong> — no limitations except duration.
            <i class="fas fa-hourglass-half" style="color: var(--primary-hover);"></i>
        </div>

        <!-- 3 CARDS with PayPal buttons -->
        <div class="plans-grid">

            <!-- FLEX PLAN (Monthly) -->
            <div class="plan-card">
                <div class="plan-header">
                    <h2>CareSuite Flex</h2>
                    <div class="price">£9.99 <small>/month</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 30 days access</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-flex" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> active for 30 days</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>

            <!-- CLINICAL PLAN (Quarterly) -->
            <div class="plan-card" style="border: 2px solid var(--primary);">
                <div class="card-badge"><i class="fas fa-leaf"></i> popular</div>
                <div class="plan-header">
                    <h2>CareSuite Clinical</h2>
                    <div class="price">£24.99 <small>/3 mo</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 90 days · save 15%</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-clinical" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> valid 90 days</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>

            <!-- INFINITE PLAN (Yearly) -->
            <div class="plan-card">
                <div class="plan-header">
                    <h2>CareSuite Infinite</h2>
                    <div class="price">£79.99 <small>/year</small></div>
                    <span class="duration-pill"><i class="far fa-calendar-alt"></i> 365 days · best value</span>
                </div>
                <div class="feature-section">
                    <h3><i class="fas fa-stethoscope"></i> complete suite</h3>
                    <ul class="feature-list">
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Patient records (unlimited)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> e-Prescribing + pharmacy</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> AI symptom checker</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Secure clinical chat</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Video consultation (HD)</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> Multi‑provider access</li>
                        <li><span class="feature-icon"><i class="fas fa-check-circle"></i></span> FHIR / HL7 integration</li>
                    </ul>
                </div>
                <div class="card-footer-btn">
                    <div id="paypal-button-infinite" class="paypal-button-container"></div>
                    <div class="time-note"><i class="far fa-clock"></i> full year access</div>
                    <div class="guarantee-badge">
                        <span class="guarantee-icon"><i class="fas fa-shield-alt"></i></span> Secure PayPal payment
                    </div>
                </div>
            </div>
        </div>

        <div class="trust-strip">
            <span><i class="fas fa-shield-alt" style="color: var(--primary);"></i> NHS / HIPAA ready</span>
            <span><i class="fas fa-lock" style="color: var(--primary);"></i> encrypted payments</span>
            <span><i class="fas fa-undo-alt" style="color: var(--primary);"></i> 30‑day guarantee</span>
        </div>

        <div class="comparison-panel">
            <h3><i class="fas fa-table"></i> plan comparison</h3>
            <table>
                <thead>
                    <tr><th style="text-align:left;">feature</th><th>flex (month)</th><th>clinical (3mo)</th><th>infinite (year)</th></tr>
                </thead>
                <tbody>
                    <tr><td class="feature-row">unlimited patient records</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">e‑prescribing + pharmacy</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">AI symptom checker</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">secure clinical chat</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">HD video consultation</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">multi‑provider access</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row">FHIR / HL7 integration</td><td class="check">✓</td><td class="check">✓</td><td class="check">✓</td></tr>
                    <tr><td class="feature-row"><strong>⏱️ subscription length</strong></td>
                        <td><span class="duration-chip">30 days</span></td>
                        <td><span class="duration-chip">90 days</span></td>
                        <td><span class="duration-chip">365 days</span></td>
                    </tr>
                </tbody>
            </table>
            <div class="mt-4 text-center" style="color: var(--text-gray-light);">
                <i class="fas fa-info-circle" style="color: var(--primary);"></i> All plans include exactly the same features. Choose your preferred duration.
            </div>
        </div>

        <div class="testimonials">
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p class="mt-2">"I needed a short subscription for a temporary clinic. The monthly plan gave me everything, no restrictions."</p>
                <p class="fw-bold mb-0">— Dr. Sarah Chen</p>
            </div>
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p>"Three months covered our pilot perfectly. Same tools as the yearly plan, just a shorter commit."</p>
                <p class="fw-bold mb-0">— James Okonkwo, practice mgr</p>
            </div>
            <div class="testi-card">
                <i class="fas fa-quote-left" style="color: var(--primary);"></i>
                <p>"Yearly is unbeatable value. All features unlocked, FHIR integration, video — everything."</p>
                <p class="fw-bold mb-0">— St. Luke's Medical</p>
            </div>
        </div>
        
        <div class="security-note">
            <span class="security-icon"><i class="fas fa-lock"></i></span>
            All payments are securely processed through PayPal. Your financial information is protected with industry-standard encryption.
        </div>
        
        <div class="payment-methods">
            <div class="payment-method">Visa</div>
            <div class="payment-method">MC</div>
            <div class="payment-method">AmEx</div>
            <div class="payment-method">PayPal</div>
        </div>

        <div class="text-center mt-4 pb-3" style="color: var(--text-gray-light);">
            <i class="fas fa-shield-heart" style="color: var(--primary);"></i> All subscriptions include 24/7 support, automatic updates, and full GDPR / HIPAA compliance.
        </div>
    </div>

    <!-- Success Screen Modal -->
    <div id="successScreen" class="success-overlay">
        <div class="success-modal">
            <div class="success-icon">
                <i class="fas fa-check"></i>
            </div>
            <h2>Payment Successful!</h2>
            <p>Your subscription has been activated successfully.</p>
            
            <div class="subscription-details" id="subscriptionDetails">
                <!-- Will be filled by JavaScript -->
            </div>
            
            <button class="btn-success" onclick="goToDashboard()">
                <i class="fas fa-arrow-right"></i> Go to Dashboard
            </button>
        </div>
    </div>

    <!-- PayPal SDK -->
    <script src="https://www.paypal.com/sdk/js?client-id=AZh0ZrAoXMk21Dk-c9S21nrL8zwMI6lOfgKyN8m5zOzAUcepvcoYcnJRvsRvRl-Pki5z7IKTgGgiMS6c&vault=true&intent=subscription"></script>

    <script>
        // Get context path for URL construction
        const contextPath = '<%=request.getContextPath()%>';
        
        // Show success screen with details
        function showSuccessScreen(response) {
            const detailsDiv = document.getElementById('subscriptionDetails');
            
            // Format dates nicely
            const startDate = new Date(response.startDate + 'T00:00:00');
            const endDate = new Date(response.endDate + 'T00:00:00');
            
            const formattedStartDate = startDate.toLocaleDateString('en-GB', { 
                day: 'numeric', 
                month: 'long', 
                year: 'numeric' 
            });
            
            const formattedEndDate = endDate.toLocaleDateString('en-GB', { 
                day: 'numeric', 
                month: 'long', 
                year: 'numeric' 
            });
            
            detailsDiv.innerHTML =
                "<div class='detail-row'>" +
                    "<span class='detail-label'>Plan:</span>" +
                    "<span class='detail-value'>" + response.planName + "</span>" +
                "</div>" +

                "<div class='detail-row'>" +
                    "<span class='detail-label'>Subscription ID:</span>" +
                    "<span class='detail-value'>" + response.subscriptionId.substring(0, 10) + "...</span>" +
                "</div>" +

                "<div class='detail-row'>" +
                    "<span class='detail-label'>Start Date:</span>" +
                    "<span class='detail-value'>" + formattedStartDate + "</span>" +
                "</div>" +

                "<div class='detail-row'>" +
                    "<span class='detail-label'>End Date:</span>" +
                    "<span class='detail-value'>" + formattedEndDate + "</span>" +
                "</div>";
            
            document.getElementById('successScreen').style.display = 'flex';
        }
        
        // Go to dashboard
        function goToDashboard() {
            window.location.href = contextPath + '/HospitalDashboard.jsp';
        }
        
        // Helper function to handle PayPal approval
        function handlePayPalApproval(data, planType, planDisplayName) {
            console.log('PayPal approved, subscription ID:', data.subscriptionID);
            
            const url = contextPath + '/subscribe?subscription_id=' + 
                       encodeURIComponent(data.subscriptionID) + 
                       '&plan=' + planType + 
                       '&plan_name=' + encodeURIComponent(planDisplayName);
            
            console.log('Calling servlet URL:', url);
            
            fetch(url, {
                method: 'GET',
                headers: {
                    'Accept': 'application/json'
                }
            })
            .then(response => {
                console.log('Response status:', response.status);
                return response.json().then(data => {
                    console.log('Response data:', data);
                    if (response.ok) {
                        if (data.status === 'success') {
                            return data;
                        } else {
                            throw new Error(data.error || 'Unknown error');
                        }
                    } else {
                        throw new Error(data.error || 'HTTP ' + response.status);
                    }
                });
            })
            .then(responseData => {
                console.log('Success:', responseData);
                showSuccessScreen(responseData);
            })
            .catch(error => {
                console.error('Error details:', error);
                alert('Error saving subscription: ' + error.message);
            });
        }
        
        // ===================== FLEX PLAN (Monthly) =====================
        if (document.getElementById('paypal-button-flex')) {
            paypal.Buttons({
                style: {
                    shape: 'pill',
                    color: 'gold',
                    layout: 'vertical',
                    label: 'subscribe'
                },
                createSubscription: function(data, actions) {
                    return actions.subscription.create({
                        plan_id: 'P-6C960684SA109102BNGL6Y7Y'
                    });
                },
                onApprove: function(data, actions) {
                    handlePayPalApproval(data, 'flex', 'CareSuite Flex');
                },
                onError: function(err) {
                    console.error('PayPal error:', err);
                    alert('PayPal error: ' + err.message);
                }
            }).render('#paypal-button-flex');
        }

        // ===================== CLINICAL PLAN (Quarterly) =====================
        if (document.getElementById('paypal-button-clinical')) {
            paypal.Buttons({
                style: {
                    shape: 'pill',
                    color: 'gold',
                    layout: 'vertical',
                    label: 'subscribe'
                },
                createSubscription: function(data, actions) {
                    return actions.subscription.create({
                        plan_id: 'P-11U25630T2337924HNGL62MA'
                    });
                },
                onApprove: function(data, actions) {
                    handlePayPalApproval(data, 'clinical', 'CareSuite Clinical');
                },
                onError: function(err) {
                    console.error('PayPal error:', err);
                    alert('PayPal error: ' + err.message);
                }
            }).render('#paypal-button-clinical');
        }

        // ===================== INFINITE PLAN (Yearly) =====================
        if (document.getElementById('paypal-button-infinite')) {
            paypal.Buttons({
                style: {
                    shape: 'pill',
                    color: 'gold',
                    layout: 'vertical',
                    label: 'subscribe'
                },
                createSubscription: function(data, actions) {
                    return actions.subscription.create({
                        plan_id: 'P-27G93228NC079305JNGL63BY'
                    });
                },
                onApprove: function(data, actions) {
                    handlePayPalApproval(data, 'infinite', 'CareSuite Infinite');
                },
                onError: function(err) {
                    console.error('PayPal error:', err);
                    alert('PayPal error: ' + err.message);
                }
            }).render('#paypal-button-infinite');
        }
    </script>
    
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>