<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Patient Vitals Entry | CareSuite</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.2/css/all.min.css">
    <style>
        :root {
            --CareSuite-primary: #1a6b54;
            --CareSuite-secondary: #2ecc71;
            --CareSuite-light: #f8f9fa;
            --CareSuite-dark: #34495e;
            --CareSuite-accent: #e8f5e9;
        }
        
        body {
            background-color: #f8fdfa;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        
        .CareSuite-header {
            background: linear-gradient(135deg, var(--CareSuite-primary), #0d503c);
            color: white;
            padding: 1.5rem 0;
            border-bottom: 4px solid var(--CareSuite-secondary);
        }
        
        .CareSuite-card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 6px 15px rgba(26, 107, 84, 0.1);
            overflow: hidden;
            border-top: 4px solid var(--CareSuite-secondary);
        }
        
        .CareSuite-card-header {
            background-color: white;
            color: var(--CareSuite-primary);
            border-bottom: 1px solid #e0f2e9;
            font-weight: 600;
            padding: 1.25rem 1.5rem;
        }
        
        .CareSuite-btn-primary {
            background-color: var(--CareSuite-primary);
            border-color: var(--CareSuite-primary);
            color: white;
            padding: 0.5rem 1.5rem;
            font-weight: 500;
            border-radius: 8px;
        }
        
        .CareSuite-btn-primary:hover {
            background-color: #0d503c;
            border-color: #0d503c;
            transform: translateY(-2px);
            transition: all 0.3s ease;
        }
        
        .CareSuite-btn-secondary {
            background-color: white;
            border-color: #ddd;
            color: var(--CareSuite-dark);
            padding: 0.5rem 1.5rem;
            font-weight: 500;
            border-radius: 8px;
        }
        
        .CareSuite-btn-secondary:hover {
            background-color: #f8f9fa;
            border-color: #ccc;
        }
        
        .form-control:focus {
            border-color: var(--CareSuite-secondary);
            box-shadow: 0 0 0 0.25rem rgba(46, 204, 113, 0.25);
        }
        
        .vital-input-group {
            position: relative;
        }
        
        .vital-icon {
            position: absolute;
            left: 12px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--CareSuite-primary);
            z-index: 5;
        }
        
        .vital-input {
            padding-left: 40px;
        }
        
        .patient-info-card {
            background-color: var(--CareSuite-accent);
            border-radius: 10px;
            border-left: 4px solid var(--CareSuite-primary);
            padding: 1rem;
        }
        
        .vital-section-title {
            color: var(--CareSuite-primary);
            font-weight: 600;
            border-bottom: 2px solid #e0f2e9;
            padding-bottom: 0.5rem;
            margin-bottom: 1.5rem;
        }
        
        .logo-container {
            display: flex;
            align-items: center;
            gap: 10px;
            font-weight: 600;
            font-size: 1.5rem;
        }
        
        .logo-icon {
            color: white;
            background-color: var(--CareSuite-secondary);
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .form-label {
            font-weight: 500;
            color: var(--CareSuite-dark);
            margin-bottom: 0.5rem;
        }
        
        .required-field::after {
            content: " *";
            color: #e74c3c;
        }
        
        .footer-info {
            font-size: 0.85rem;
            color: #7f8c8d;
            text-align: center;
            margin-top: 2rem;
            padding-top: 1rem;
            border-top: 1px solid #ecf0f1;
        }
    </style>
</head>
<body>
    <!-- Header -->
    <div class="CareSuite-header">
        <div class="container">
            <div class="logo-container">
                <div class="logo-icon">
                    <i class="fas fa-heartbeat"></i>
                </div>
                <span>CareSuite</span>
            </div>
            <p class="mb-0 mt-2" style="opacity: 0.9;">
                <i class="fas fa-stethoscope me-1"></i> Nursing Station - Patient Vitals Entry
            </p>
        </div>
    </div>

    <div class="container my-5">
        <%
            String appointmentId = request.getParameter("appointmentId");
            String patientName = "", doctorName = "", hospitalName = "";
            int patientId = 0, doctorId = 0, hospitalId = 0;

            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
                Connection conn = DriverManager.getConnection(
                    "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                    "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                    "fmfadmin",
                    "@Azure#2025Db!"
                );

                String sql = "SELECT a.id AS appointment_id, a.hospital_id, p.id AS patient_id, d.id AS doctor_id, " +
                             "p.name AS patient_name, d.name AS doctor_name, h.name AS hospital_name " +
                             "FROM appointments a " +
                             "JOIN patients p ON a.patient_id = p.id " +
                             "JOIN doctors d ON a.doctor_id = d.id " +
                             "JOIN hospitals h ON a.hospital_id = h.id " +
                             "WHERE a.id = ?";
                PreparedStatement ps = conn.prepareStatement(sql);
                ps.setString(1, appointmentId);
                ResultSet rs = ps.executeQuery();
                if (rs.next()) {
                    patientName = rs.getString("patient_name");
                    doctorName = rs.getString("doctor_name");
                    hospitalName = rs.getString("hospital_name");
                    patientId = rs.getInt("patient_id");
                    doctorId = rs.getInt("doctor_id");
                    hospitalId = rs.getInt("hospital_id");
                }
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        %>

        <div class="row justify-content-center">
            <div class="col-lg-10">
                <!-- Patient Info Card -->
                <div class="patient-info-card mb-4">
                    <div class="row">
                        <div class="col-md-4">
                            <div class="d-flex align-items-center">
                                <i class="fas fa-user-injured fa-lg me-3" style="color: var(--CareSuite-primary);"></i>
                                <div>
                                    <div class="text-muted small">Patient</div>
                                    <div class="fw-bold"><%= patientName %></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="d-flex align-items-center">
                                <i class="fas fa-user-md fa-lg me-3" style="color: var(--CareSuite-primary);"></i>
                                <div>
                                    <div class="text-muted small">Doctor</div>
                                    <div class="fw-bold"><%= doctorName %></div>
                                </div>
                            </div>
                        </div>
                        <div class="col-md-4">
                            <div class="d-flex align-items-center">
                                <i class="fas fa-hospital fa-lg me-3" style="color: var(--CareSuite-primary);"></i>
                                <div>
                                    <div class="text-muted small">Hospital</div>
                                    <div class="fw-bold"><%= hospitalName %></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <!-- Main Form Card -->
                <div class="CareSuite-card">
                    <div class="CareSuite-card-header d-flex align-items-center">
                        <i class="fas fa-clipboard-check me-2"></i>
                        <span>Patient Vital Details Entry</span>
                        <span class="ms-auto badge bg-success">Appointment ID: <%= appointmentId %></span>
                    </div>
                    
                    <div class="card-body p-4">
                        <form action="SaveVitalsServlet" method="post" id="vitalsForm">
                            <!-- Hidden Fields -->
                            <input type="hidden" name="appointmentId" value="<%= appointmentId %>">
                            <input type="hidden" name="patientId" value="<%= patientId %>">
                            <input type="hidden" name="doctorId" value="<%= doctorId %>">
                            <input type="hidden" name="hospitalId" value="<%= hospitalId %>">

                            <h5 class="vital-section-title">
                                <i class="fas fa-heartbeat me-2"></i>Vital Signs
                            </h5>
                            
                            <!-- First Row of Vital Inputs -->
                            <div class="row mb-4">
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label required-field">
                                        <i class="fas fa-user-clock me-1"></i> Age
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-birthday-cake"></i>
                                        <input type="number" name="age" class="form-control vital-input" required min="0" max="150" placeholder="Patient age">
                                    </div>
                                    <div class="form-text">Patient's age in years</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label required-field">
                                        <i class="fas fa-tint me-1"></i> Blood Pressure
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-heart"></i>
                                        <input type="text" name="blood_pressure" class="form-control vital-input" required 
                                               placeholder="120/80" pattern="\d{2,3}/\d{2,3}">
                                    </div>
                                    <div class="form-text">Format: systolic/diastolic</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label required-field">
                                        <i class="fas fa-syringe me-1"></i> Sugar Level
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-flask"></i>
                                        <input type="text" name="sugar_level" class="form-control vital-input" required 
                                               placeholder="mg/dL" pattern="\d+(\.\d+)?">
                                    </div>
                                    <div class="form-text">Fasting blood sugar in mg/dL</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label required-field">
                                        <i class="fas fa-weight me-1"></i> Weight
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-weight-scale"></i>
                                        <input type="number" name="weight" step="0.1" class="form-control vital-input" required 
                                               min="0" max="300" placeholder="kg">
                                    </div>
                                    <div class="form-text">Patient's weight in kilograms</div>
                                </div>
                            </div>
                            
                            <!-- Second Row of Vital Inputs -->
                            <div class="row mb-4">
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label required-field">
                                        <i class="fas fa-ruler-vertical me-1"></i> Height
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-person"></i>
                                        <input type="number" name="height" step="0.1" class="form-control vital-input" required 
                                               min="0" max="250" placeholder="cm">
                                    </div>
                                    <div class="form-text">Height in centimeters</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label">
                                        <i class="fas fa-thermometer-half me-1"></i> Temperature
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-temperature-high"></i>
                                        <input type="number" name="temperature" step="0.1" class="form-control vital-input" 
                                               min="34" max="42" placeholder="°C">
                                    </div>
                                    <div class="form-text">Body temperature in Celsius</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label">
                                        <i class="fas fa-lungs me-1"></i> Respiratory Rate
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-wind"></i>
                                        <input type="number" name="respiratory_rate" class="form-control vital-input" 
                                               min="10" max="40" placeholder="breaths/min">
                                    </div>
                                    <div class="form-text">Breaths per minute</div>
                                </div>
                                
                                <div class="col-md-6 col-lg-3 mb-3">
                                    <label class="form-label">
                                        <i class="fas fa-heart me-1"></i> Pulse Rate
                                    </label>
                                    <div class="vital-input-group">
                                        <i class="vital-icon fas fa-heart-pulse"></i>
                                        <input type="number" name="pulse_rate" class="form-control vital-input" 
                                               min="40" max="200" placeholder="beats/min">
                                    </div>
                                    <div class="form-text">Heart rate per minute</div>
                                </div>
                            </div>
                            
                            <!-- Additional Notes -->
                            <div class="mb-4">
                                <label class="form-label">
                                    <i class="fas fa-notes-medical me-1"></i> Additional Notes
                                </label>
                                <div class="vital-input-group">
                                    <i class="vital-icon fas fa-comment-medical"></i>
                                    <textarea name="notes" class="form-control vital-input" rows="3" 
                                              placeholder="Any additional observations or notes..."></textarea>
                                </div>
                            </div>
                            
                            <!-- Action Buttons -->
                            <div class="d-flex justify-content-between align-items-center pt-3 border-top">
                                <div>
                                    <button type="submit" class="btn CareSuite-btn-primary me-2">
                                        <i class="fas fa-save me-2"></i>Save Vitals
                                    </button>
                                    <button type="button" class="btn CareSuite-btn-secondary" onclick="resetForm()">
                                        <i class="fas fa-redo me-2"></i>Reset Form
                                    </button>
                                </div>
                                <a href="NurseDashboard.jsp" class="btn CareSuite-btn-secondary">
                                    <i class="fas fa-times me-2"></i>Cancel & Return to Dashboard
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
                
                <!-- Footer Info -->
                <div class="footer-info">
                    <i class="fas fa-shield-alt me-1"></i> 
                    <strong>CareSuite</strong> - Secure Patient Management System | 
                    <i class="fas fa-calendar-check ms-2 me-1"></i> Appointment ID: <%= appointmentId %> | 
                    <i class="fas fa-clock ms-2 me-1"></i> <%= new java.util.Date() %>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Form validation and reset
        function resetForm() {
            if (confirm("Are you sure you want to reset all entered vital signs?")) {
                document.getElementById("vitalsForm").reset();
            }
        }
        
        // Form submission validation
        document.getElementById("vitalsForm").addEventListener("submit", function(event) {
            const bloodPressure = document.getElementsByName("blood_pressure")[0].value;
            const bpPattern = /^\d{2,3}\/\d{2,3}$/;
            
            if (!bpPattern.test(bloodPressure)) {
                alert("Please enter blood pressure in the correct format (e.g., 120/80).");
                event.preventDefault();
                return false;
            }
            
            // Additional validation can be added here
            
            return true;
        });
        
        // Input validation for blood pressure
        document.getElementsByName("blood_pressure")[0].addEventListener("input", function(e) {
            let value = e.target.value;
            // Allow only numbers and slash
            value = value.replace(/[^0-9\/]/g, '');
            e.target.value = value;
        });
        
        // Input validation for sugar level
        document.getElementsByName("sugar_level")[0].addEventListener("input", function(e) {
            let value = e.target.value;
            // Allow only numbers and decimal point
            value = value.replace(/[^0-9.]/g, '');
            e.target.value = value;
        });
    </script>
</body>
</html>