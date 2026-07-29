<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Privacy Policy | CareSuite</title>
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

    .privacy-card {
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

    .privacy-icon {
      font-size: 3rem;
      margin-bottom: 1rem;
      display: block;
    }

    .card-body {
      padding: 2.5rem;
    }

    h1 {
      color: #ffffff;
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

    .warning-box {
      background-color: #fff8e1;
      border-left: 4px solid #ffb300;
      padding: 1.25rem;
      margin: 1.5rem 0;
      border-radius: 0 8px 8px 0;
    }

    .warning-box i {
      color: #ff9800;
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
      background-color: #e3f2fd;
      border-radius: 8px;
      padding: 1rem;
      margin: 2rem 0;
      border-left: 4px solid #2196f3;
      font-size: 0.9rem;
    }

    .data-table {
      width: 100%;
      border-collapse: collapse;
      margin: 1.5rem 0;
      background: white;
      border-radius: 8px;
      overflow: hidden;
      box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    }

    .data-table th {
      background-color: var(--primary-light-green);
      color: var(--dark-green);
      font-weight: 600;
      padding: 1rem;
      text-align: left;
      border-bottom: 2px solid var(--border-color);
    }

    .data-table td {
      padding: 1rem;
      border-bottom: 1px solid var(--border-color);
    }

    .data-table tr:last-child td {
      border-bottom: none;
    }

    .data-table tr:hover {
      background-color: #f8fff8;
    }

    .contact-info {
      background: linear-gradient(135deg, #f8fff8, var(--primary-light-green));
      border-radius: 12px;
      padding: 2rem;
      margin: 2rem 0;
      border: 1px solid var(--border-color);
    }

    /* Responsive adjustments */
    @media (max-width: 768px) {
      .card-body {
        padding: 1.5rem;
      }
      
      .card-header {
        padding: 1.5rem;
      }
      
      .privacy-icon {
        font-size: 2.5rem;
      }
      
      .data-table {
        display: block;
        overflow-x: auto;
      }
    }
    
    @media (max-width: 576px) {
      .card-body {
        padding: 1.25rem;
      }
      
      .card-header {
        padding: 1.25rem;
      }
      
      .privacy-icon {
        font-size: 2rem;
      }
      
      .contact-info {
        padding: 1.5rem;
      }
    }

    .cookie-consent-banner {
      position: fixed;
      bottom: 0;
      left: 0;
      right: 0;
      background: white;
      padding: 1.5rem;
      box-shadow: 0 -2px 20px rgba(0,0,0,0.1);
      z-index: 1000;
      border-top: 3px solid var(--primary-green);
      display: none;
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
  <div class="privacy-card">
    <div class="card-header">
      <i class="fas fa-shield-alt privacy-icon"></i>
      <h1 class="mb-2">CareSuite Privacy Policy</h1>
      <p class="mb-0">Protecting Your Health Information with Highest Standards</p>
    </div>
    
    <div class="card-body">
      <div class="last-updated">
        <i class="fas fa-calendar-alt me-2"></i>
        <strong>Effective Date:</strong> January 1, 2024 | <strong>Last Updated:</strong> December 15, 2024
      </div>

      <div class="table-of-contents">
        <h3><i class="fas fa-list"></i> Quick Navigation</h3>
        <ul class="toc-list">
          <li><a href="#introduction"><i class="fas fa-info-circle"></i> Introduction</a></li>
          <li><a href="#information-collected"><i class="fas fa-database"></i> Information We Collect</a></li>
          <li><a href="#how-we-use"><i class="fas fa-cogs"></i> How We Use Your Information</a></li>
          <li><a href="#data-sharing"><i class="fas fa-share-alt"></i> Data Sharing & Disclosure</a></li>
          <li><a href="#data-security"><i class="fas fa-lock"></i> Data Security</a></li>
          <li><a href="#your-rights"><i class="fas fa-user-shield"></i> Your Rights</a></li>
          <li><a href="#health-data"><i class="fas fa-heartbeat"></i> Special Health Data Provisions</a></li>
          <li><a href="#cookies"><i class="fas fa-cookie-bite"></i> Cookies & Tracking</a></li>
          <li><a href="#children"><i class="fas fa-child"></i> Children's Privacy</a></li>
          <li><a href="#changes"><i class="fas fa-sync-alt"></i> Policy Changes</a></li>
          <li><a href="#contact"><i class="fas fa-envelope"></i> Contact Us</a></li>
        </ul>
      </div>

      <div class="section-divider"></div>

      <!-- Section 1 -->
      <h2 id="introduction">1. Introduction</h2>
      <p>Welcome to CareSuite. We are committed to protecting your privacy and safeguarding your personal and health information. This Privacy Policy explains how we collect, use, disclose, and protect your information when you use our healthcare management platform.</p>
      
      <div class="highlight-box">
        <p><i class="fas fa-heartbeat"></i> <strong>Health Information Protection:</strong> As a healthcare platform, we adhere to higher standards of data protection, including compliance with HIPAA, GDPR, and other applicable healthcare privacy regulations.</p>
      </div>

      <!-- Section 2 -->
      <h2 id="information-collected">2. Information We Collect</h2>
      
      <h3>2.1 Information You Provide Directly</h3>
      <table class="data-table">
        <thead>
          <tr>
            <th>Data Category</th>
            <th>Examples</th>
            <th>Purpose</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><strong>Personal Information</strong></td>
            <td>Name, email, phone, address, date of birth</td>
            <td>Account creation, identification, communication</td>
          </tr>
          <tr>
            <td><strong>Health Information</strong></td>
            <td>Medical history, prescriptions, allergies, blood group, appointment details</td>
            <td>Healthcare management, treatment coordination</td>
          </tr>
          <tr>
            <td><strong>Hospital Information</strong></td>
            <td>License numbers, accreditation, staff details, facility information</td>
            <td>Service verification, compliance</td>
          </tr>
          <tr>
            <td><strong>Financial Information</strong></td>
            <td>Payment details, insurance information (encrypted)</td>
            <td>Billing, insurance processing</td>
          </tr>
        </tbody>
      </table>

      <h3>2.2 Automatically Collected Information</h3>
      <ul>
        <li><strong>Device Information:</strong> IP address, browser type, operating system</li>
        <li><strong>Usage Data:</strong> Pages visited, features used, time spent on platform</li>
        <li><strong>Location Data:</strong> General location (city level) for service optimization</li>
        <li><strong>Cookies & Similar Technologies:</strong> For functionality and analytics</li>
      </ul>

      <!-- Section 3 -->
      <h2 id="how-we-use">3. How We Use Your Information</h2>
      
      <div class="highlight-box">
        <p><i class="fas fa-stethoscope"></i> <strong>Primary Purpose:</strong> We use your information primarily to provide, maintain, and improve our healthcare services, and to facilitate communication between patients and healthcare providers.</p>
      </div>

      <h3>3.1 Specific Uses Include:</h3>
      <ul>
        <li>Providing and personalizing healthcare management services</li>
        <li>Facilitating appointments and medical consultations</li>
        <li>Managing medical records and prescriptions</li>
        <li>Processing payments and insurance claims</li>
        <li>Communicating service updates and health reminders</li>
        <li>Improving platform functionality and user experience</li>
        <li>Complying with legal obligations and healthcare regulations</li>
        <li>Ensuring platform security and preventing fraud</li>
      </ul>

      <!-- Section 4 -->
      <h2 id="data-sharing">4. Data Sharing & Disclosure</h2>
      
      <div class="warning-box">
        <p><i class="fas fa-exclamation-triangle"></i> <strong>Limited Sharing:</strong> We do not sell your personal or health information. Sharing occurs only as necessary for service provision or as required by law.</p>
      </div>

      <h3>4.1 With Your Consent</h3>
      <p>We share information with healthcare providers, hospitals, and other entities only with your explicit consent for treatment purposes.</p>

      <h3>4.2 Service Providers</h3>
      <p>We engage trusted third-party providers for:</p>
      <ul>
        <li>Payment processing (PCI DSS compliant)</li>
        <li>Cloud hosting and data storage</li>
        <li>Technical support and maintenance</li>
        <li>Analytics and improvement services</li>
      </ul>

      <h3>4.3 Legal Requirements</h3>
      <p>We may disclose information when required by law, such as:</p>
      <ul>
        <li>Compliance with court orders or legal processes</li>
        <li>Protection of rights, property, or safety</li>
        <li>Public health emergencies or disease control</li>
        <li>Regulatory compliance and audits</li>
      </ul>

      <!-- Section 5 -->
      <h2 id="data-security">5. Data Security</h2>
      
      <div class="highlight-box">
        <p><i class="fas fa-lock"></i> <strong>Enterprise-Grade Security:</strong> We implement industry-leading security measures to protect your health information, including end-to-end encryption, regular security audits, and strict access controls.</p>
      </div>

      <h3>5.1 Security Measures Include:</h3>
      <ul>
        <li><strong>Encryption:</strong> AES-256 encryption for data at rest and TLS 1.3 for data in transit</li>
        <li><strong>Access Controls:</strong> Role-based access, multi-factor authentication</li>
        <li><strong>Regular Audits:</strong> Security assessments and penetration testing</li>
        <li><strong>Staff Training:</strong> HIPAA and data protection training for all employees</li>
        <li><strong>Backup & Recovery:</strong> Regular backups and disaster recovery plans</li>
      </ul>

      <!-- Section 6 -->
      <h2 id="your-rights">6. Your Rights</h2>
      
      <p>Depending on your jurisdiction, you may have the following rights regarding your personal information:</p>
      
      <table class="data-table">
        <thead>
          <tr>
            <th>Right</th>
            <th>Description</th>
            <th>How to Exercise</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td><strong>Access</strong></td>
            <td>Request copies of your personal data</td>
            <td>Submit request through account settings or contact DPO</td>
          </tr>
          <tr>
            <td><strong>Correction</strong></td>
            <td>Request correction of inaccurate data</td>
            <td>Edit profile or submit correction request</td>
          </tr>
          <tr>
            <td><strong>Deletion</strong></td>
            <td>Request deletion of your data (with exceptions)</td>
            <td>Submit deletion request through platform</td>
          </tr>
          <tr>
            <td><strong>Restriction</strong></td>
            <td>Request restriction of processing</td>
            <td>Contact Data Protection Officer</td>
          </tr>
          <tr>
            <td><strong>Portability</strong></td>
            <td>Request transfer of data to another organization</td>
            <td>Submit portability request</td>
          </tr>
          <tr>
            <td><strong>Objection</strong></td>
            <td>Object to certain processing activities</td>
            <td>Adjust privacy settings or contact us</td>
          </tr>
        </tbody>
      </table>

      <!-- Section 7 -->
      <h2 id="health-data">7. Special Health Data Provisions</h2>
      
      <div class="highlight-box">
        <p><i class="fas fa-user-md"></i> <strong>Protected Health Information (PHI):</strong> Health information receives special protection under healthcare privacy laws. We maintain additional safeguards for PHI as required by HIPAA and similar regulations.</p>
      </div>

      <h3>7.1 Notice of Privacy Practices</h3>
      <p>For healthcare providers and patients in the United States, our <a href="#" style="color: var(--primary-green);">HIPAA Notice of Privacy Practices</a> provides additional information about how we handle protected health information.</p>

      <h3>7.2 Data Retention</h3>
      <ul>
        <li><strong>Medical Records:</strong> Retained as required by healthcare regulations (typically 6-10 years)</li>
        <li><strong>Account Information:</strong> Retained while account is active, plus reasonable period after</li>
        <li><strong>Financial Records:</strong> Retained as required by tax and financial regulations</li>
        <li><strong>Deletion Requests:</strong> Health records may be archived rather than deleted to comply with legal requirements</li>
      </ul>

      <!-- Section 8 -->
      <h2 id="cookies">8. Cookies & Tracking Technologies</h2>
      
      <p>We use cookies and similar technologies to:</p>
      <ul>
        <li>Remember your preferences and login information</li>
        <li>Analyze platform usage and improve services</li>
        <li>Provide secure authentication</li>
        <li>Personalize your experience</li>
      </ul>

      <h3>8.1 Cookie Management</h3>
      <p>You can control cookies through your browser settings. However, disabling certain cookies may affect platform functionality.</p>

      <!-- Section 9 -->
      <h2 id="children">9. Children's Privacy</h2>
      
      <div class="warning-box">
        <p><i class="fas fa-child"></i> <strong>Minors:</strong> Our services are not directed to children under 16. We do not knowingly collect information from children without parental consent. Parents or guardians may create accounts for minors with appropriate supervision.</p>
      </div>

      <!-- Section 10 -->
      <h2 id="changes">10. Changes to This Policy</h2>
      
      <p>We may update this Privacy Policy periodically. We will notify you of significant changes by:</p>
      <ul>
        <li>Posting the updated policy on this page with a new "Last Updated" date</li>
        <li>Sending email notifications to registered users</li>
        <li>Displaying prominent notices on the platform</li>
      </ul>
      <p>We encourage you to review this Privacy Policy regularly to stay informed about how we protect your information.</p>

      <!-- Section 11 -->
      <h2 id="contact">11. Contact Us</h2>
      
      <div class="contact-info">
        <h3><i class="fas fa-headset"></i> Data Protection Office</h3>
        <p>If you have questions, concerns, or requests regarding this Privacy Policy or your personal information, please contact our Data Protection Officer:</p>
        
        <ul>
          <li><strong>Data Protection Officer:</strong> Dr. Sarah Johnson</li>
          <li><strong>Email:</strong> dpo@CareSuite.com</li>
          <li><strong>Phone:</strong> +1 (800) 555-PRIV (7748)</li>
          <li><strong>Address:</strong> CareSuite Healthcare Solutions Ltd<br>
              Attn: Data Protection Office<br>
              123 Health Tech Park, Suite 500<br>
              Medical District, NY 10001</li>
        </ul>
        
        <p><strong>Response Time:</strong> We aim to respond to all privacy-related inquiries within 30 days.</p>
        
        <p><strong>Regulatory Authority:</strong> If you have unresolved privacy concerns, you may contact your local data protection authority.</p>
      </div>

      <div class="section-divider"></div>

      <div class="d-flex justify-content-between align-items-center mt-4">
        <a href="signup.jsp" class="btn btn-back">
          <i class="fas fa-arrow-left me-2"></i> Back to Signup
        </a>
        <div>
          <button onclick="window.print()" class="btn me-2" style="background-color: var(--primary-light-green); color: var(--primary-green); padding: 0.75rem 1.5rem; border-radius: 8px;">
            <i class="fas fa-print me-2"></i> Print Policy
          </button>
          <a href="terms.jsp" class="btn" style="background-color: var(--dark-green); color: white; padding: 0.75rem 1.5rem; border-radius: 8px; text-decoration: none;">
            <i class="fas fa-file-contract me-2"></i> View Terms
          </a>
        </div>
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
      <a href="terms.jsp">Terms & Conditions</a>
      <a href="contact.jsp">Contact Us</a>
    </div>
    <p class="mb-2">&copy; 2024 CareSuite Healthcare Solutions Ltd. All rights reserved.</p>
    <p class="text-muted small">This Privacy Policy complies with HIPAA, GDPR, CCPA, and other applicable data protection regulations.</p>
  </div>
</div>

<!-- Cookie Consent Banner -->
<div class="cookie-consent-banner" id="cookieBanner">
  <div class="container">
    <div class="row align-items-center">
      <div class="col-md-8">
        <p class="mb-0"><i class="fas fa-cookie-bite me-2"></i> We use cookies to enhance your experience and ensure platform security. By continuing to use CareSuite, you consent to our use of cookies as described in our <a href="#cookies" style="color: var(--primary-green); text-decoration: underline;">Privacy Policy</a>.</p>
      </div>
      <div class="col-md-4 text-md-end mt-2 mt-md-0">
        <button class="btn btn-sm me-2" onclick="acceptCookies()" style="background-color: var(--primary-green); color: white; border-radius: 6px;">
          Accept All
        </button>
        <button class="btn btn-sm" onclick="rejectCookies()" style="background-color: transparent; border: 1px solid var(--border-color); border-radius: 6px;">
          Essential Only
        </button>
      </div>
    </div>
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
        
        // Update URL without page reload
        history.pushState(null, null, targetId);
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

    // Print functionality
    const printBtn = document.querySelector('button[onclick="window.print()"]');
    printBtn.addEventListener('click', function() {
      const printStyle = document.createElement('style');
      printStyle.innerHTML = `
        @media print {
          .navbar, .footer, .btn-back, button, .cookie-consent-banner { display: none !important; }
          body { background: white !important; }
          .privacy-card { box-shadow: none !important; border: 1px solid #ddd !important; }
          .highlight-box, .warning-box { background-color: #f8f8f8 !important; }
          .data-table { break-inside: avoid; }
          a[href]::after { content: " (" attr(href) ")"; }
        }
      `;
      document.head.appendChild(printStyle);
      
      window.onafterprint = function() {
        document.head.removeChild(printStyle);
      };
    });

    // Cookie consent banner
    if (!localStorage.getItem('CareSuite-cookies-accepted')) {
      setTimeout(() => {
        document.getElementById('cookieBanner').style.display = 'block';
      }, 1000);
    }
  });

  function acceptCookies() {
    localStorage.setItem('CareSuite-cookies-accepted', 'all');
    document.getElementById('cookieBanner').style.display = 'none';
  }

  function rejectCookies() {
    localStorage.setItem('CareSuite-cookies-accepted', 'essential');
    document.getElementById('cookieBanner').style.display = 'none';
  }

  // Handle browser back/forward buttons
  window.addEventListener('popstate', function() {
    const hash = window.location.hash;
    if (hash) {
      const targetElement = document.querySelector(hash);
      if (targetElement) {
        window.scrollTo({
          top: targetElement.offsetTop - 80,
          behavior: 'smooth'
        });
      }
    }
  });
</script>

</body>
</html>