<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Signup | CareSuite</title>
  <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
  <link rel="stylesheet" href="https://unpkg.com/leaflet/dist/leaflet.css" />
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
      --transition: all 0.4s cubic-bezier(0.175, 0.885, 0.32, 1.1);
    }

    body {
      font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
      background: linear-gradient(135deg, #f8fff8 0%, #e8f5e9 100%);
      min-height: 100vh;
      display: flex;
      align-items: center;
      color: var(--text-color);
      padding: 1rem 0;
    }

    .signup-container {
      max-width: 800px;
      width: 100%;
      margin: 0 auto;
    }

    .signup-card {
      background: white;
      border-radius: var(--card-radius);
      box-shadow: var(--shadow);
      overflow: hidden;
      transition: var(--transition);
      border: 1px solid var(--border-color);
    }

    .card-header {
      background: linear-gradient(135deg, var(--primary-green), var(--dark-green));
      color: white;
      padding: 2rem;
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
      margin-bottom: 0.5rem;
      display: block;
    }

    .card-body {
      padding: 2rem;
    }

    .form-control, .form-select {
      border-radius: 8px;
      padding: 0.75rem;
      border: 1px solid var(--border-color);
      transition: var(--transition);
      font-size: 0.9rem;
      background-color: #fcfefc;
    }

    .form-control:focus, .form-select:focus {
      border-color: var(--primary-green);
      box-shadow: 0 0 0 0.2rem rgba(46, 125, 50, 0.25);
      background-color: white;
    }

    .role-selection {
      display: flex;
      gap: 1rem;
      margin-bottom: 1.5rem;
    }

    .role-option {
      flex: 1;
      text-align: center;
      padding: 1rem;
      border: 2px solid var(--border-color);
      border-radius: 8px;
      cursor: pointer;
      transition: var(--transition);
      background: white;
    }

    .role-option:hover {
      border-color: var(--accent-green);
      background: var(--primary-light-green);
      transform: translateY(-3px);
    }

    .role-option.selected {
      border-color: var(--primary-green);
      background: var(--primary-light-green);
      color: var(--primary-green);
      box-shadow: 0 5px 15px rgba(46, 125, 50, 0.1);
    }

    .role-option input[type="radio"] {
      display: none;
    }

    .role-icon {
      font-size: 1.5rem;
      margin-bottom: 0.5rem;
      display: block;
    }

    .btn-primary {
      background-color: var(--primary-green);
      border: none;
      padding: 0.75rem 1.5rem;
      border-radius: 8px;
      font-weight: 600;
      transition: var(--transition);
      width: 100%;
    }

    .btn-primary:hover {
      background-color: var(--dark-green);
      transform: translateY(-2px);
      box-shadow: 0 8px 20px rgba(46, 125, 50, 0.2);
    }

    .form-label {
      font-weight: 600;
      color: var(--dark-green);
      margin-bottom: 0.5rem;
      font-size: 0.9rem;
    }

    .input-group {
      position: relative;
    }

    .input-icon {
      position: absolute;
      left: 12px;
      top: 50%;
      transform: translateY(-50%);
      color: var(--secondary-green);
      z-index: 3;
    }

    .input-group .form-control {
      padding-left: 40px;
    }

    .password-strength {
      height: 4px;
      background: #e9ecef;
      border-radius: 2px;
      margin-top: 0.25rem;
      overflow: hidden;
    }

    .password-strength-bar {
      height: 100%;
      width: 0%;
      transition: var(--transition);
      border-radius: 2px;
    }

    .strength-weak { background: #dc3545; width: 25%; }
    .strength-fair { background: #fd7e14; width: 50%; }
    .strength-good { background: #ffc107; width: 75%; }
    .strength-strong { background: var(--primary-green); width: 100%; }

    .login-link {
      text-align: center;
      margin-top: 1.5rem;
      color: #6c757d;
    }

    .login-link a {
      color: var(--primary-green);
      text-decoration: none;
      font-weight: 500;
    }

    .login-link a:hover {
      text-decoration: underline;
    }

    .form-section {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 1rem;
      margin-bottom: 1rem;
      transition: var(--transition);
      opacity: 1;
      transform: translateY(0);
      max-height: 1000px;
      overflow: hidden;
    }

    .form-section.hidden {
      opacity: 0;
      transform: translateY(-10px);
      max-height: 0;
      margin-bottom: 0;
      overflow: hidden;
    }

    .form-section .full-width {
      grid-column: 1 / -1;
    }

    /* Error Message Styling */
    .error-message {
      color: #dc3545;
      background-color: #f8d7da;
      border: 1px solid #f5c6cb;
      border-radius: 8px;
      padding: 0.75rem 1rem;
      margin-bottom: 1rem;
      font-size: 0.9rem;
    }

    /* Success Message Styling */
    .success-message {
      color: var(--primary-green);
      background-color: #d4edda;
      border: 1px solid #c3e6cb;
      border-radius: 8px;
      padding: 0.75rem 1rem;
      margin-bottom: 1rem;
      font-size: 0.9rem;
    }

    /* Responsive adjustments */
    @media (max-width: 768px) {
      .form-section {
        grid-template-columns: 1fr;
      }
      
      .role-selection {
        flex-direction: column;
      }
      
      .card-body {
        padding: 1.25rem;
      }
      
      .card-header {
        padding: 1.5rem;
      }
      
      .medical-icon {
        font-size: 2.5rem;
      }
    }
    
    @media (max-width: 576px) {
      body {
        padding: 0.5rem;
      }
      
      .card-header {
        padding: 1rem;
      }
      
      .medical-icon {
        font-size: 2rem;
      }
      
      .card-body {
        padding: 1rem;
      }
    }

    /* Animation for form transition */
    @keyframes slideIn {
      from { 
        opacity: 0;
        transform: translateY(20px);
      }
      to { 
        opacity: 1;
        transform: translateY(0);
      }
    }

    .slide-in {
      animation: slideIn 0.5s ease forwards;
    }

    .section-title {
      color: var(--dark-green);
      font-weight: 600;
      margin: 1rem 0;
      padding-bottom: 0.5rem;
      border-bottom: 2px solid var(--primary-light-green);
      grid-column: 1 / -1;
    }
  </style>
</head>
<body>

<div class="container">
  <div class="signup-container">
    <div class="signup-card">
      <div class="card-header">
         <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 80px; height: 80px; object-fit: contain;border-radius: 50%;">
        <h2 class="mb-0">Join CareSuite</h2>
        <p class="mb-0 mt-2">Seamless Healthcare Management, Simplified</p>
      </div>
      
      <div class="card-body">
        <!-- Display error/success messages -->
        <% if(request.getAttribute("error") != null) { %>
          <div class="error-message">
            <i class="fas fa-exclamation-circle me-2"></i>
            <%= request.getAttribute("error") %>
          </div>
        <% } %>
        
        <% if(request.getParameter("success") != null) { %>
          <div class="success-message">
            <i class="fas fa-check-circle me-2"></i>
            Registration successful! Please login.
          </div>
        <% } %>

        <form action="signupServlet" method="post" enctype="multipart/form-data" id="signupForm">

          <!-- Role Selection -->
          <div class="mb-3">
            <label class="form-label">Select Your Role</label>
            <div class="role-selection">
              <label class="role-option selected" data-role="patient">
                <input type="radio" name="role" value="patient" required checked>
                <i class="fas fa-user-injured role-icon"></i>
                <div>Patient</div>
                <small class="text-muted">Book appointments & manage health</small>
              </label>
              <label class="role-option" data-role="hospital">
                <input type="radio" name="role" value="hospital" required>
                <i class="fas fa-hospital role-icon"></i>
                <div>Hospital</div>
                <small class="text-muted">Manage staff & operations</small>
              </label>
            </div>
          </div>

          <!-- Common Fields -->
          <div class="form-section" id="commonFields">
            <div class="mb-3">
              <label class="form-label">Full Name</label>
              <div class="input-group">
                <i class="fas fa-user input-icon"></i>
                <input type="text" name="name" class="form-control" placeholder="Enter your full name" required
                       value="<%= request.getParameter("name") != null ? request.getParameter("name") : "" %>">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">Email Address</label>
              <div class="input-group">
                <i class="fas fa-envelope input-icon"></i>
                <input type="email" name="email" class="form-control" placeholder="your.email@example.com" required
                       value="<%= request.getParameter("email") != null ? request.getParameter("email") : "" %>">
              </div>
            </div>
          </div>

          <div class="mb-3">
            <label class="form-label">Password</label>
            <div class="input-group">
              <i class="fas fa-lock input-icon"></i>
              <input type="password" name="password" id="password" class="form-control" 
                     placeholder="Create a strong password" required>
            </div>
            <div class="password-strength mt-2">
              <div class="password-strength-bar" id="passwordStrength"></div>
            </div>
            <small class="text-muted">Use 8+ characters with mix of letters, numbers & symbols</small>
          </div>

          <!-- Patient Fields -->
          <div id="patientFields" class="form-section slide-in">
            <div class="section-title">Patient Information</div>
            
            <div class="mb-3">
              <label class="form-label">Contact Number</label>
              <div class="input-group">
                <i class="fas fa-phone input-icon"></i>
                <input type="text" name="contact" class="form-control" placeholder="+1 (555) 123-4567"
                       value="<%= request.getParameter("contact") != null ? request.getParameter("contact") : "" %>">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">Gender</label>
              <select name="gender" class="form-select">
                <option value="">Select Gender</option>
                <option value="Male" <%= "Male".equals(request.getParameter("gender")) ? "selected" : "" %>>Male</option>
                <option value="Female" <%= "Female".equals(request.getParameter("gender")) ? "selected" : "" %>>Female</option>
                <option value="Other" <%= "Other".equals(request.getParameter("gender")) ? "selected" : "" %>>Other</option>
                <option value="Prefer not to say" <%= "Prefer not to say".equals(request.getParameter("gender")) ? "selected" : "" %>>Prefer not to say</option>
              </select>
            </div>
            
            <div class="mb-3">
              <label class="form-label">Blood Group</label>
              <select name="blood_group" class="form-select">
                <option value="">Select Blood Group</option>
                <option value="A+" <%= "A+".equals(request.getParameter("blood_group")) ? "selected" : "" %>>A+</option>
                <option value="A-" <%= "A-".equals(request.getParameter("blood_group")) ? "selected" : "" %>>A-</option>
                <option value="B+" <%= "B+".equals(request.getParameter("blood_group")) ? "selected" : "" %>>B+</option>
                <option value="B-" <%= "B-".equals(request.getParameter("blood_group")) ? "selected" : "" %>>B-</option>
                <option value="AB+" <%= "AB+".equals(request.getParameter("blood_group")) ? "selected" : "" %>>AB+</option>
                <option value="AB-" <%= "AB-".equals(request.getParameter("blood_group")) ? "selected" : "" %>>AB-</option>
                <option value="O+" <%= "O+".equals(request.getParameter("blood_group")) ? "selected" : "" %>>O+</option>
                <option value="O-" <%= "O-".equals(request.getParameter("blood_group")) ? "selected" : "" %>>O-</option>
              </select>
            </div>

            <div class="mb-3">
              <label class="form-label">Age</label>
              <input type="number" name="age" class="form-control" min="0" max="120" placeholder="Enter age"
                     value="<%= request.getParameter("age") != null ? request.getParameter("age") : "" %>">
            </div>
          </div>

          <!-- Hospital Fields -->
          <div id="hospitalFields" class="form-section hidden">
            <div class="section-title">Hospital Information</div>
            
            <div class="mb-3 full-width">
              <label class="form-label">Hospital Name</label>
              <div class="input-group">
                <i class="fas fa-hospital input-icon"></i>
                <input type="text" name="hospitalName" id="hospitalName" class="form-control" 
                       placeholder="Enter Hospital Name"
                       value="<%= request.getParameter("hospitalName") != null ? request.getParameter("hospitalName") : "" %>">
              </div>
            </div>

            <!-- Hospital Contact Information -->
            <div class="mb-3">
              <label class="form-label">Phone</label>
              <div class="input-group">
                <i class="fas fa-phone input-icon"></i>
                <input type="text" name="phone" id="phone" class="form-control" 
                       placeholder="Hospital phone number"
                       value="<%= request.getParameter("phone") != null ? request.getParameter("phone") : "" %>">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">Official Email</label>
              <div class="input-group">
                <i class="fas fa-envelope input-icon"></i>
                <input type="email" name="official_email" id="official_email" class="form-control" 
                       placeholder="Hospital official email"
                       value="<%= request.getParameter("official_email") != null ? request.getParameter("official_email") : "" %>">
              </div>
            </div>

            <!-- Hospital Identification -->
            <div class="mb-3">
              <label class="form-label">ODS Code</label>
              <div class="input-group">
                <i class="fas fa-id-card input-icon"></i>
                <input type="text" name="ods_code" id="ods_code" class="form-control" 
                       placeholder="Organization Data Service code"
                       value="<%= request.getParameter("ods_code") != null ? request.getParameter("ods_code") : "" %>">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">Organization Type</label>
              <select name="organisation_type" class="form-select">
                <option value="">Select Type</option>
                <option value="Public" <%= "Public".equals(request.getParameter("organisation_type")) ? "selected" : "" %>>Public</option>
                <option value="Private" <%= "Private".equals(request.getParameter("organisation_type")) ? "selected" : "" %>>Private</option>
                <option value="Charity" <%= "Charity".equals(request.getParameter("organisation_type")) ? "selected" : "" %>>Charity</option>
                <option value="Teaching" <%= "Teaching".equals(request.getParameter("organisation_type")) ? "selected" : "" %>>Teaching</option>
                <option value="Specialist" <%= "Specialist".equals(request.getParameter("organisation_type")) ? "selected" : "" %>>Specialist</option>
              </select>
            </div>

            <!-- Hospital Address -->
            <div class="mb-3 full-width">
              <label class="form-label">Address Line</label>
              <div class="input-group">
                <i class="fas fa-map-marker-alt input-icon"></i>
                <input type="text" id="addressLine" name="addressLine" class="form-control" 
                       placeholder="Street / Area / Landmark"
                       value="<%= request.getParameter("addressLine") != null ? request.getParameter("addressLine") : "" %>">
              </div>
            </div>

            <div class="mb-3">
              <label class="form-label">City</label>
              <input type="text" id="city" name="city" class="form-control" placeholder="City"
                     value="<%= request.getParameter("city") != null ? request.getParameter("city") : "" %>">
            </div>

            <div class="mb-3">
              <label class="form-label">State</label>
              <input type="text" id="state" name="state" class="form-control" placeholder="State"
                     value="<%= request.getParameter("state") != null ? request.getParameter("state") : "" %>">
            </div>

            <div class="mb-3">
              <label class="form-label">Country</label>
              <input type="text" id="country" name="country" class="form-control" placeholder="Country"
                     value="<%= request.getParameter("country") != null ? request.getParameter("country") : "" %>">
            </div>

            <div class="mb-3">
              <label class="form-label">Pincode</label>
              <input type="text" id="pincode" name="pincode" class="form-control" placeholder="Pincode"
                     value="<%= request.getParameter("pincode") != null ? request.getParameter("pincode") : "" %>">
            </div>
            
            <div class="mb-3 full-width">
  <label class="form-label">Pin Hospital Location</label>
  <div id="hospitalMap" style="height:350px;border-radius:10px;"></div>

  <small class="text-muted">
    Click on the map to set the hospital location.
  </small>

  <div class="row mt-2">
    <div class="col">
      <input type="text" id="latDisplay" class="form-control" placeholder="Latitude" readonly>
    </div>
    <div class="col">
      <input type="text" id="lngDisplay" class="form-control" placeholder="Longitude" readonly>
    </div>
  </div>
</div>
            
            <div class="mb-3 full-width">
              <label class="form-label">Specialization</label>
              <div class="input-group">
                <i class="fas fa-stethoscope input-icon"></i>
                <input type="text" name="specialization" class="form-control" 
                       placeholder="e.g., Cardiology, Pediatrics, General"
                       value="<%= request.getParameter("specialization") != null ? request.getParameter("specialization") : "" %>">
              </div>
            </div>

            <!-- Hidden input for final combined location -->
            <input type="hidden" name="location" id="location">
            <input type="hidden" name="latitude" id="latitude">
			<input type="hidden" name="longitude" id="longitude">
          </div>

          <!-- Common Upload Field -->
          <div class="mb-3 full-width">
            <label class="form-label">Profile Image / Hospital Logo</label>
            <input type="file" name="imageFile" class="form-control" accept="image/*">
            <small class="text-muted">Upload your profile image or hospital logo (max 5MB, optional)</small>
          </div>

          <div class="form-check mb-3">
            <input class="form-check-input" type="checkbox" id="terms" required>
            <label class="form-check-label" for="terms">
              I agree to the <a href="Terms.jsp" class="text-decoration-none">Terms & Conditions</a> and 
              <a href="privacy.jsp" class="text-decoration-none">Privacy Policy</a>
            </label>
          </div>

          <button type="submit" class="btn btn-primary mt-3">
            <i class="fas fa-user-plus me-2"></i> Create Account
          </button>
          
          <div class="login-link">
            Already have an account? <a href="login.jsp">Sign in here</a>
          </div>
        </form>
      </div>
    </div>
  </div>
</div>
<script src="https://unpkg.com/leaflet/dist/leaflet.js"></script>
<script>
document.addEventListener("DOMContentLoaded", function () {
  const form = document.getElementById("signupForm");
  const roleOptions = document.querySelectorAll(".role-option");
  const patientFields = document.getElementById("patientFields");
  const hospitalFields = document.getElementById("hospitalFields");
  const passwordInput = document.getElementById("password");
  const passwordStrength = document.getElementById("passwordStrength");
  const termsCheckbox = document.getElementById("terms");

  // Check if there was an error and restore the role selection
  const errorRole = "<%= request.getParameter("role") != null ? request.getParameter("role") : "" %>";
  if (errorRole) {
    const selectedRadio = document.querySelector(`input[name="role"][value="${errorRole}"]`);
    if (selectedRadio) {
      selectedRadio.checked = true;
      // Trigger role change
      const roleOption = selectedRadio.closest('.role-option');
      roleOptions.forEach(opt => opt.classList.remove("selected"));
      roleOption.classList.add("selected");
      
      if (errorRole === "hospital") {
        patientFields.classList.add("hidden");
        patientFields.classList.remove("slide-in");
        hospitalFields.classList.remove("hidden");
        hospitalFields.classList.add("slide-in");
      }
    }
  }

  // Password strength indicator
  passwordInput.addEventListener("input", function() {
    const password = this.value;
    let strength = 0;
    
    if (password.length >= 8) strength++;
    if (/[A-Z]/.test(password)) strength++;
    if (/[0-9]/.test(password)) strength++;
    if (/[^A-Za-z0-9]/.test(password)) strength++;
    
    // Update strength bar
    passwordStrength.className = "password-strength-bar";
    if (strength === 0) {
      passwordStrength.classList.add("strength-weak");
    } else if (strength === 1) {
      passwordStrength.classList.add("strength-weak");
    } else if (strength === 2) {
      passwordStrength.classList.add("strength-fair");
    } else if (strength === 3) {
      passwordStrength.classList.add("strength-good");
    } else if (strength === 4) {
      passwordStrength.classList.add("strength-strong");
    }
  });

  // Toggle required attributes
  function toggleRequired(role) {
    const hospitalInputs = hospitalFields.querySelectorAll("input:not([type='hidden']), select");

    hospitalInputs.forEach(input => {
      if (role === "hospital") {
        input.setAttribute("required", "required");
        patientFields.classList.add("hidden");
        patientFields.classList.remove("slide-in");

        setTimeout(() => {
          hospitalFields.classList.remove("hidden");
          hospitalFields.classList.add("slide-in");

          // Fix Leaflet map rendering
          map.invalidateSize();

        }, 300);

        toggleRequired("hospital");
      } else {
        input.removeAttribute("required");
      }
    });
  }

  // Default state (PATIENT)
  toggleRequired("patient");

  // Role click handling with animation
  roleOptions.forEach(option => {
    option.addEventListener("click", function() {
      const role = this.dataset.role;
      
      // Don't do anything if same role clicked
      if (this.classList.contains("selected")) return;
      
      // Update selected UI
      roleOptions.forEach(opt => opt.classList.remove("selected"));
      this.classList.add("selected");
      this.querySelector("input").checked = true;

      // Animate form transition
      if (role === "patient") {
        // Hide hospital fields with animation
        hospitalFields.classList.add("hidden");
        hospitalFields.classList.remove("slide-in");
        
        // Show patient fields with animation
        setTimeout(() => {
          patientFields.classList.remove("hidden");
          patientFields.classList.add("slide-in");
        }, 300);
        
        toggleRequired("patient");
      } else {
        // Hide patient fields with animation
        patientFields.classList.add("hidden");
        patientFields.classList.remove("slide-in");
        
        // Show hospital fields with animation
        setTimeout(() => {
          hospitalFields.classList.remove("hidden");
          hospitalFields.classList.add("slide-in");
        }, 300);
        
        toggleRequired("hospital");
      }
    });
  });

  // Form submission
  form.addEventListener("submit", function(e) {
    // Check terms and conditions
    if (!termsCheckbox.checked) {
      e.preventDefault();
      alert("Please agree to the Terms & Conditions and Privacy Policy.");
      termsCheckbox.focus();
      return false;
    }

    const role = document.querySelector('input[name="role"]:checked').value;
    const password = passwordInput.value;

    // Password validation
    if (password.length < 8) {
      e.preventDefault();
      alert("Password must be at least 8 characters long.");
      passwordInput.focus();
      return false;
    }

    // Role-specific validation
    if (role === "patient") {
      const ageInput = document.querySelector('input[name="age"]');
      if (ageInput.value && (ageInput.value < 0 || ageInput.value > 120)) {
        e.preventDefault();
        alert("Please enter a valid age between 0 and 120.");
        ageInput.focus();
        return false;
      }
    } else if (role === "hospital") {

    	const addressLine = document.getElementById("addressLine").value.trim();
    	const city = document.getElementById("city").value.trim();
    	const state = document.getElementById("state").value.trim();
    	const country = document.getElementById("country").value.trim();
    	const pincode = document.getElementById("pincode").value.trim();

    	

    	if (!addressLine || !city || !state || !country || !pincode) {
    	  e.preventDefault();
    	  alert("Hospital address is mandatory. Please fill all address fields.");
    	  return false;
    	}


    	const finalAddress = addressLine + ", " + city + ", " + state + ", " + country + " - " + pincode;


    	  // CONFIRM address
    	  

    	  // SET hidden field ONCE
    	  document.getElementById("location").value = finalAddress;

    	  // Validate ODS code
    	  const odsCode = document.getElementById("ods_code").value.trim();
    	  if (odsCode && odsCode.length < 3) {
    	    e.preventDefault();
    	    alert("ODS code should be at least 3 characters long.");
    	    return false;
    	  }
    	  
    	  const lat = document.getElementById("latitude").value;
    	  const lng = document.getElementById("longitude").value;

    	  if(!lat || !lng){
    	    e.preventDefault();
    	    alert("Please pin the hospital location on the map.");
    	    return false;
    	  }

    	  // Validate phone
    	  const phone = document.getElementById("phone").value.trim();
    	  if (phone && !/^[\d\s\-\+\(\)]{10,20}$/.test(phone)) {
    	    e.preventDefault();
    	    alert("Please enter a valid phone number.");
    	    return false;
    	  }

    	  // Validate official email
    	  const officialEmail = document.getElementById("official_email").value.trim();
    	  if (officialEmail && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(officialEmail)) {
    	    e.preventDefault();
    	    alert("Please enter a valid official email address.");
    	    return false;
    	  }
    	}

    
    // Show loading state
    const submitBtn = form.querySelector('button[type="submit"]');
    const originalText = submitBtn.innerHTML;
    submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i> Creating Account...';
    submitBtn.disabled = true;
    
    // Form will submit normally after all validations
    return true;
  });

  // File size validation
  const fileInput = form.querySelector('input[type="file"]');
  fileInput.addEventListener('change', function() {
    const file = this.files[0];
    if (file) {
      const maxSize = 5 * 1024 * 1024; // 5MB
      if (file.size > maxSize) {
        alert("File size exceeds 5MB limit. Please choose a smaller file.");
        this.value = "";
      }
      
      // Validate file type
      const validTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
      if (!validTypes.includes(file.type)) {
        alert("Please select a valid image file (JPEG, PNG, GIF, or WebP).");
        this.value = "";
      }
    }
  });

  // Add some visual feedback to form inputs
  const formInputs = document.querySelectorAll('.form-control, .form-select');
  formInputs.forEach(input => {
    input.addEventListener('focus', function() {
      this.style.borderColor = 'var(--primary-green)';
      this.style.boxShadow = '0 0 0 0.2rem rgba(46, 125, 50, 0.25)';
    });
    
    input.addEventListener('blur', function() {
      this.style.borderColor = '';
      this.style.boxShadow = '';
    });
  });
});
//Initialize map
// Initialize map
var map = L.map('hospitalMap').setView([8.7642,78.1348],10);

L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',{
  maxZoom:19
}).addTo(map);

var marker;

map.on('click',function(e){

  var lat = e.latlng.lat;
  var lng = e.latlng.lng;

  if(marker){
    map.removeLayer(marker);
  }

  marker = L.marker([lat,lng]).addTo(map);

  document.getElementById("latitude").value = lat;
  document.getElementById("longitude").value = lng;

  document.getElementById("latDisplay").value = lat;
  document.getElementById("lngDisplay").value = lng;

});
</script>


</body>
</html>