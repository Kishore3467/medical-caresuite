<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Terms & Conditions | CareSuite</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
  <style>
    :root {
      --primary-green: #2e7d32;
      --primary-light-green: #e8f5e9;
      --secondary-green: #4caf50;
      --accent-green: #8bc34a;
      --dark-green: #1b5e20;
      --light-color: #f8f9fa;
      --dark-color: #212529;
      --text-color: #333333;
      --border-color: #dce7dc;
      --shadow: 0 4px 12px rgba(46, 125, 50, 0.1);
      --card-radius: 16px;
      --transition: all 0.3s ease;
    }

    body {
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background: linear-gradient(135deg, #f8fff8 0%, #e8f5e9 100%);
      color: var(--text-color);
      line-height: 1.6;
    }

    .navbar {
      background: white;
      box-shadow: 0 2px 15px rgba(46, 125, 50, 0.1);
      padding: 1rem 0;
    }

    .navbar-brand {
      font-weight: 700;
      font-size: 1.5rem;
      color: var(--primary-green) !important;
    }

    .navbar-brand i {
      color: var(--primary-green);
      margin-right: 8px;
    }

    .main-container {
      max-width: 1000px;
      margin: 2rem auto;
      padding: 0 1rem;
    }

    .terms-card {
      background: white;
      border-radius: var(--card-radius);
      box-shadow: var(--shadow);
      overflow: hidden;
      border: 1px solid var(--border-color);
      margin-bottom: 2rem;
    }

    .card-header {
      background: linear-gradient(135deg, var(--primary-green), var(--dark-green));
      color: white;
      padding: 2.5rem;
      text-align: center;
      position: relative;
      overflow: hidden;
    }

    .card-header::before {
      content: "";
      position: absolute;
      top: 0;
      left: 0;
      width: 100%;
      height: 100%;
      background-image: url('data:image/svg+xml;utf8,<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><rect fill="none" width="100" height="100"/><path fill="white" fill-opacity="0.1" d="M30,30 L70,30 L70,70 L30,70 Z M20,20 L80,20 L80,80 L20,80 Z"/></svg>');
    }

    .medical-icon {
      font-size: 3rem;
      margin-bottom: 1rem;
      display: block;
    }

    .card-body {
      padding: 2.5rem;
    }

    h1 {
      color: #ffffff
      font-weight: 700;
      margin-bottom: 1.5rem;
      border-bottom: 2px solid var(--primary-light-green);
      padding-bottom: 0.5rem;
    }

    h2 {
      color: var(--primary-green);
      font-weight: 600;
      margin-top: 2rem;
      margin-bottom: 1rem;
      font-size: 1.5rem;
    }

    h3 {
      color: var(--secondary-green);
      font-weight: 600;
      margin-top: 1.5rem;
      margin-bottom: 0.75rem;
      font-size: 1.25rem;
    }

    .section-divider {
      height: 1px;
      background: linear-gradient(to right, transparent, var(--border-color), transparent);
      margin: 2rem 0;
    }

    .highlight-box {
      background-color: var(--primary-light-green);
      border-left: 4px solid var(--primary-green);
      padding: 1.25rem;
      margin: 1.5rem 0;
      border-radius: 0 8px 8px 0;
    }

    .highlight-box i {
      color: var(--primary-green);
      margin-right: 0.5rem;
    }

    ul, ol {
      padding-left: 1.5rem;
      margin-bottom: 1.5rem;
    }

    li {
      margin-bottom: 0.5rem;
      padding-left: 0.5rem;
    }

    .table-of-contents {
      background: var(--primary-light-green);
      border-radius: 12px;
      padding: 1.5rem;
      margin: 2rem 0;
      border: 1px solid var(--border-color);
    }

    .table-of-contents h3 {
      margin-top: 0;
      color: var(--dark-green);
    }

    .toc-list {
      list-style-type: none;
      padding-left: 0;
    }

    .toc-list li {
      margin-bottom: 0.75rem;
      padding-left: 0;
    }

    .toc-list a {
      color: var(--primary-green);
      text-decoration: none;
      display: flex;
      align-items: center;
      transition: var(--transition);
    }

    .toc-list a:hover {
      color: var(--dark-green);
      text-decoration: underline;
      transform: translateX(5px);
    }

    .toc-list i {
      margin-right: 0.75rem;
      font-size: 0.9rem;
    }

    .btn-back {
      background-color: var(--primary-green);
      color: white;
      border: none;
      padding: 0.75rem 1.5rem;
      border-radius: 8px;
      font-weight: 600;
      transition: var(--transition);
      display: inline-flex;
      align-items: center;
      margin-top: 1rem;
    }

    .btn-back:hover {
      background-color: var(--dark-green);
      transform: translateY(-2px);
      box-shadow: 0 8px 20px rgba(46, 125, 50, 0.2);
      color: white;
    }

    .footer {
      background: white;
      padding: 2rem 0;
      margin-top: 3rem;
      border-top: 1px solid var(--border-color);
      text-align: center;
      color: #666;
    }

    .footer-links a {
      color: var(--primary-green);
      text-decoration: none;
      margin: 0 1rem;
    }

    .footer-links a:hover {
      text-decoration: underline;
    }

    .definition-term {
      font-weight: 600;
      color: var(--dark-green);
    }

    .last-updated {
      background-color: #fff8e1;
      border-radius: 8px;
      padding: 1rem;
      margin: 2rem 0;
      border-left: 4px solid #ffb300;
      font-size: 0.9rem;
    }

    /* Responsive adjustments */
    @media (max-width: 768px) {
      .card-body {
        padding: 1.5rem;
      }
      
      .card-header {
        padding: 1.5rem;
      }
      
      .medical-icon {
        font-size: 2.5rem;
      }
    }
    
    @media (max-width: 576px) {
      .card-body {
        padding: 1.25rem;
      }
      
      .card-header {
        padding: 1.25rem;
      }
      
      .medical-icon {
        font-size: 2rem;
      }
    }
  </style>
</head>
<body>

<!-- Navigation Bar -->
<nav class="navbar navbar-expand-lg">
  <div class="container">
    <a class="navbar-brand" href="index.jsp">
      <i class="fas fa-heartbeat"></i> CareSuite
    </a>
    <div class="navbar-nav">
      <a class="nav-link" href="signup.jsp" style="color: var(--primary-green);">Back to Signup</a>
    </div>
  </div>
</nav>

<div class="main-container">
  <div class="terms-card">
    <div class="card-header">
      <i class="fas fa-file-contract medical-icon"></i>
      <h1 class="mb-2">CareSuite Terms & Conditions</h1>
      <p class="mb-0">Effective Date: January 1, 2024</p>
    </div>
    
    <div class="card-body">
      <div class="last-updated">
        <i class="fas fa-info-circle me-2"></i>
        <strong>Last Updated:</strong> December 15, 2024 | Please read these terms carefully before using CareSuite services.
      </div>

      <div class="table-of-contents">
        <h3><i class="fas fa-list"></i> Table of Contents</h3>
        <ul class="toc-list">
          <li><a href="#acceptance"><i class="fas fa-check-circle"></i> Acceptance of Terms</a></li>
          <li><a href="#services"><i class="fas fa-heartbeat"></i> Description of Services</a></li>
          <li><a href="#registration"><i class="fas fa-user-plus"></i> User Registration</a></li>
          <li><a href="#privacy"><i class="fas fa-shield-alt"></i> Privacy & Data Protection</a></li>
          <li><a href="#user-responsibilities"><i class="fas fa-user-check"></i> User Responsibilities</a></li>
          <li><a href="#medical-disclaimer"><i class="fas fa-exclamation-triangle"></i> Medical Disclaimer</a></li>
          <li><a href="#intellectual-property"><i class="fas fa-copyright"></i> Intellectual Property</a></li>
          <li><a href="#termination"><i class="fas fa-ban"></i> Termination</a></li>
          <li><a href="#limitation-liability"><i class="fas fa-balance-scale"></i> Limitation of Liability</a></li>
          <li><a href="#changes"><i class="fas fa-sync-alt"></i> Changes to Terms</a></li>
          <li><a href="#contact"><i class="fas fa-envelope"></i> Contact Information</a></li>
        </ul>
      </div>

      <div class="section-divider"></div>

      <!-- Section 1 -->
      <h2 id="acceptance">1. Acceptance of Terms</h2>
      <p>By accessing and using CareSuite ("the Platform"), you agree to be bound by these Terms and Conditions ("Terms"). If you disagree with any part of these Terms, you may not access our services.</p>
      
      <div class="highlight-box">
        <p><i class="fas fa-exclamation-circle"></i> <strong>Important:</strong> These Terms constitute a legally binding agreement between you and CareSuite Healthcare Solutions Ltd.</p>
      </div>

      <!-- Section 2 -->
      <h2 id="services">2. Description of Services</h2>
      <p>CareSuite is a comprehensive healthcare management platform that provides:</p>
      <ul>
        <li><strong>For Patients:</strong> Appointment booking, medical record access, prescription management, and health tracking</li>
        <li><strong>For Hospitals:</strong> Staff management, patient scheduling, inventory tracking, and operational analytics</li>
        <li><strong>For Healthcare Providers:</strong> Patient management tools, scheduling systems, and communication platforms</li>
      </ul>
      <p>We reserve the right to modify, suspend, or discontinue any service at any time without prior notice.</p>

      <!-- Section 3 -->
      <h2 id="registration">3. User Registration</h2>
      <p>To access certain features, you must register for an account. You agree to:</p>
      <ol>
        <li>Provide accurate, current, and complete information during registration</li>
        <li>Maintain and promptly update your account information</li>
        <li>Maintain the security of your password and accept all risks of unauthorized access</li>
        <li>Notify us immediately of any security breach or unauthorized use of your account</li>
        <li>Be responsible for all activities that occur under your account</li>
      </ol>

      <div class="highlight-box">
        <p><i class="fas fa-user-md"></i> <strong>Hospital Registration:</strong> Hospitals must provide valid accreditation details and maintain updated license information. CareSuite reserves the right to verify hospital credentials.</p>
      </div>

      <!-- Section 4 -->
      <h2 id="privacy">4. Privacy & Data Protection</h2>
      <p>Your privacy is important to us. Our <a href="privacy.jsp" style="color: var(--primary-green);">Privacy Policy</a> explains how we collect, use, and protect your personal and medical information.</p>
      
      <h3>4.1 Health Data Protection</h3>
      <p>We implement industry-standard security measures to protect health information, including:</p>
      <ul>
        <li>End-to-end encryption for sensitive medical data</li>
        <li>Regular security audits and vulnerability assessments</li>
        <li>Compliance with applicable healthcare data protection regulations</li>
        <li>Access controls and authentication protocols</li>
      </ul>

      <!-- Section 5 -->
      <h2 id="user-responsibilities">5. User Responsibilities</h2>
      <p>As a user of CareSuite, you agree to:</p>
      <ul>
        <li>Use the Platform only for lawful purposes and in accordance with these Terms</li>
        <li>Not engage in any activity that interferes with or disrupts the Platform</li>
        <li>Not attempt to gain unauthorized access to any part of the Platform</li>
        <li>Provide accurate and complete medical information when relevant</li>
        <li>Respect the confidentiality of medical information accessed through the Platform</li>
      </ul>

      <!-- Section 6 -->
      <h2 id="medical-disclaimer">6. Medical Disclaimer</h2>
      <div class="highlight-box" style="border-left-color: #dc3545;">
        <p><i class="fas fa-stethoscope"></i> <strong>Important Medical Disclaimer:</strong> CareSuite is a healthcare management platform, NOT a medical service provider. The Platform does not provide medical advice, diagnosis, or treatment.</p>
      </div>
      
      <p><span class="definition-term">Healthcare Professionals:</span> The Platform facilitates connections but does not guarantee the qualifications, credentials, or competence of any healthcare provider.</p>
      <p><span class="definition-term">Medical Emergencies:</span> In case of a medical emergency, contact your local emergency services immediately. Do not rely on CareSuite for emergency medical assistance.</p>

      <!-- Section 7 -->
      <h2 id="intellectual-property">7. Intellectual Property</h2>
      <p>The CareSuite Platform, including its original content, features, functionality, and design, are owned by CareSuite Healthcare Solutions Ltd and are protected by international copyright, trademark, patent, trade secret, and other intellectual property laws.</p>
      
      <h3>7.1 License Grant</h3>
      <p>Subject to your compliance with these Terms, we grant you a limited, non-exclusive, non-transferable, revocable license to access and use the Platform for your personal or internal business purposes.</p>

      <!-- Section 8 -->
      <h2 id="termination">8. Termination</h2>
      <p>We may terminate or suspend your account and access to the Platform immediately, without prior notice or liability, for any reason, including if you breach these Terms.</p>
      <p>Upon termination, your right to use the Platform will cease immediately. If you wish to terminate your account, you may simply discontinue using the Platform.</p>

      <!-- Section 9 -->
      <h2 id="limitation-liability">9. Limitation of Liability</h2>
      <p>To the maximum extent permitted by applicable law, CareSuite shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from:</p>
      <ul>
        <li>Your use or inability to use the Platform</li>
        <li>Any unauthorized access to or use of our servers and/or any personal information stored therein</li>
        <li>Any interruption or cessation of transmission to or from the Platform</li>
        <li>Any bugs, viruses, or similar that may be transmitted through the Platform</li>
      </ul>

      <!-- Section 10 -->
      <h2 id="changes">10. Changes to Terms</h2>
      <p>We reserve the right to modify or replace these Terms at any time. We will provide notice of significant changes by posting the new Terms on this page and updating the "Effective Date" at the top.</p>
      <p>Your continued use of the Platform after any changes constitutes acceptance of those changes.</p>

      <!-- Section 11 -->
      <h2 id="contact">11. Contact Information</h2>
      <p>If you have any questions about these Terms, please contact us:</p>
      <ul>
        <li><strong>Email:</strong> legal@CareSuite.com</li>
        <li><strong>Address:</strong> CareSuite Healthcare Solutions Ltd, 123 Health Tech Park, Medical District, NY 10001</li>
        <li><strong>Phone:</strong> +1 (800) 555-HEAL</li>
      </ul>

      <div class="section-divider"></div>

      <div class="d-flex justify-content-between align-items-center mt-4">
        <a href="signup.jsp" class="btn btn-back">
          <i class="fas fa-arrow-left me-2"></i> Back to Signup
        </a>
        <button onclick="window.print()" class="btn" style="background-color: var(--primary-light-green); color: var(--primary-green); padding: 0.75rem 1.5rem; border-radius: 8px;">
          <i class="fas fa-print me-2"></i> Print Terms
        </button>
      </div>
    </div>
  </div>
</div>

<!-- Footer -->
<div class="footer">
  <div class="container">
    <div class="footer-links mb-3">
      <a href="index.jsp">Home</a>
      <a href="signup.jsp">Sign Up</a>
      <a href="login.jsp">Login</a>
      <a href="privacy.jsp">Privacy Policy</a>
      <a href="contact.jsp">Contact Us</a>
    </div>
    <p class="mb-2">&copy; 2024 CareSuite Healthcare Solutions Ltd. All rights reserved.</p>
    <p class="text-muted small">These Terms & Conditions are legally binding. Consult with legal counsel if you have questions about your rights and obligations.</p>
  </div>
</div>

<script>
  document.addEventListener("DOMContentLoaded", function() {
    // Smooth scrolling for table of contents links
    document.querySelectorAll('.toc-list a').forEach(anchor => {
      anchor.addEventListener('click', function(e) {
        e.preventDefault();
        const targetId = this.getAttribute('href');
        const targetElement = document.querySelector(targetId);
        
        window.scrollTo({
          top: targetElement.offsetTop - 80,
          behavior: 'smooth'
        });
      });
    });

    // Highlight current section in table of contents while scrolling
    const sections = document.querySelectorAll('h2[id], h3[id]');
    const tocLinks = document.querySelectorAll('.toc-list a');
    
    window.addEventListener('scroll', function() {
      let current = '';
      
      sections.forEach(section => {
        const sectionTop = section.offsetTop;
        const sectionHeight = section.clientHeight;
        if (pageYOffset >= (sectionTop - 100)) {
          current = section.getAttribute('id');
        }
      });

      tocLinks.forEach(link => {
        link.classList.remove('active');
        if (link.getAttribute('href') === '#' + current) {
          link.classList.add('active');
          link.style.color = 'var(--dark-green)';
          link.style.fontWeight = '600';
        } else {
          link.style.color = '';
          link.style.fontWeight = '';
        }
      });
    });

    // Print functionality enhancement
    const printBtn = document.querySelector('button[onclick="window.print()"]');
    printBtn.addEventListener('click', function() {
      // Add print-specific styles temporarily
      const printStyle = document.createElement('style');
      printStyle.innerHTML = `
        @media print {
          .navbar, .footer, .btn-back, button { display: none !important; }
          body { background: white !important; }
          .terms-card { box-shadow: none !important; border: 1px solid #ddd !important; }
          .highlight-box { background-color: #f8f8f8 !important; }
        }
      `;
      document.head.appendChild(printStyle);
      
      // Remove after printing
      window.onafterprint = function() {
        document.head.removeChild(printStyle);
      };
    });
  });
</script>

</body>
</html>