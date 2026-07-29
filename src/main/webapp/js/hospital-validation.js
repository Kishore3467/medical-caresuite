/**
 * Hospital Dashboard Form Validation
 * Complete validation for all forms on the hospital dashboard
 * Author: CareSuite Team
 * Version: 1.0
 */

// ============================================
// DOM Content Loaded - Initialize All Validations
// ============================================
document.addEventListener('DOMContentLoaded', function() {
    
    // Initialize all form validations
    initDoctorFormValidation();
    initNurseFormValidation();
    initReceptionistFormValidation();
    initPharmacistFormValidation();
    initPharmacyBillerFormValidation();
    initLabAssistantFormValidation();
    initSupportStaffFormValidation();
    initRoomFormValidation();
    initHospitalProfileValidation();
    
    // Initialize input event listeners for real-time validation
    initRealTimeValidation();
});

// ============================================
// Utility Functions
// ============================================

/**
 * Display error message for a form field
 */
function showError(input, message) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    // Remove existing error
    const existingError = formGroup.querySelector('.error-message');
    if (existingError) existingError.remove();
    
    // Add error class to input
    input.classList.add('is-invalid');
    input.classList.remove('is-valid');
    
    // Create error message element
    const errorDiv = document.createElement('div');
    errorDiv.className = 'error-message text-danger small mt-1';
    errorDiv.innerHTML = `<i class="fas fa-exclamation-circle me-1"></i>${message}`;
    formGroup.appendChild(errorDiv);
}

/**
 * Clear error message for a form field
 */
function clearError(input) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    input.classList.remove('is-invalid');
    input.classList.add('is-valid');
    
    const error = formGroup.querySelector('.error-message');
    if (error) error.remove();
}

/**
 * Validate email format
 */
function isValidEmail(email) {
    const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
    return emailRegex.test(email);
}

/**
 * Validate phone number (Indian format)
 */
function isValidPhone(phone) {
    const phoneRegex = /^[6-9]\d{9}$/;
    return phoneRegex.test(phone);
}

/**
 * Validate name (letters, spaces, dots, hyphens)
 */
function isValidName(name) {
    const nameRegex = /^[a-zA-Z\s\.\-']+$/;
    return nameRegex.test(name);
}

/**
 * Show toast notification
 */
function showToast(message, type = 'success') {
    // Check if toast container exists, create if not
    let toastContainer = document.querySelector('.toast-container');
    if (!toastContainer) {
        toastContainer = document.createElement('div');
        toastContainer.className = 'toast-container position-fixed bottom-0 end-0 p-3';
        toastContainer.style.zIndex = '1100';
        document.body.appendChild(toastContainer);
    }
    
    // Create toast element
    const toast = document.createElement('div');
    toast.className = `toast align-items-center text-white bg-${type === 'success' ? 'success' : 'danger'} border-0`;
    toast.setAttribute('role', 'alert');
    toast.setAttribute('aria-live', 'assertive');
    toast.setAttribute('aria-atomic', 'true');
    
    toast.innerHTML = `
        <div class="d-flex">
            <div class="toast-body">
                <i class="fas ${type === 'success' ? 'fa-check-circle' : 'fa-exclamation-triangle'} me-2"></i>
                ${message}
            </div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    `;
    
    toastContainer.appendChild(toast);
    const bsToast = new bootstrap.Toast(toast, { delay: 3000 });
    bsToast.show();
    
    // Remove toast after hide
    toast.addEventListener('hidden.bs.toast', () => toast.remove());
}

// ============================================
// Doctor Form Validation
// ============================================

function initDoctorFormValidation() {
    const doctorForm = document.getElementById('doctorForm');
    if (!doctorForm) return;
    
    // Get form fields
    const doctorMode = document.getElementById('doctorMode');
    const existingDoctorId = document.getElementById('existingDoctorId');
    const nameInput = doctorForm.querySelector('input[name="name"]');
    const emailInput = doctorForm.querySelector('input[name="email"]');
    const qualificationInput = doctorForm.querySelector('input[name="qualification"]');
    const specializationSelect = doctorForm.querySelector('select[name="specialization"]');
    const phoneInput = doctorForm.querySelector('input[name="phone"]');
    const consultationFee = doctorForm.querySelector('input[name="consultation_fee"]');
    const startTime = document.getElementById('startTime');
    const endTime = document.getElementById('endTime');
    
    // Real-time validation for new doctor fields
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Doctor name is required');
            } else if (!isValidName(this.value)) {
                showError(this, 'Please enter a valid name (letters only)');
            } else {
                clearError(this);
            }
        });
    }
    
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Email address is required');
            } else if (!isValidEmail(this.value)) {
                showError(this, 'Please enter a valid email address');
            } else {
                clearError(this);
            }
        });
    }
    
    if (qualificationInput) {
        qualificationInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Qualification is required');
            } else if (this.value.trim().length < 3) {
                showError(this, 'Please enter a valid qualification');
            } else {
                clearError(this);
            }
        });
    }
    
    if (specializationSelect) {
        specializationSelect.addEventListener('change', function() {
            if (!this.value) {
                showError(this, 'Please select a specialization');
            } else {
                clearError(this);
            }
        });
    }
    
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            if (this.value.trim() && !isValidPhone(this.value)) {
                showError(this, 'Please enter a valid 10-digit phone number');
            } else {
                clearError(this);
            }
        });
    }
    
    if (consultationFee) {
        consultationFee.addEventListener('input', function() {
            const value = parseFloat(this.value);
            if (!this.value.trim()) {
                showError(this, 'Consultation fee is required');
            } else if (isNaN(value) || value < 0) {
                showError(this, 'Please enter a valid fee amount');
            } else {
                clearError(this);
            }
        });
    }
    
    // Time validation
    if (startTime && endTime) {
        function validateTimeRange() {
            if (startTime.value && endTime.value) {
                if (startTime.value >= endTime.value) {
                    showError(endTime, 'End time must be after start time');
                    return false;
                } else {
                    clearError(endTime);
                    return true;
                }
            }
            return true;
        }
        
        startTime.addEventListener('change', validateTimeRange);
        endTime.addEventListener('change', validateTimeRange);
    }
    
    // Doctor mode toggle validation
    if (doctorMode) {
        doctorMode.addEventListener('change', function() {
            const newBlock = document.getElementById('newDoctorBlock');
            const existingBlock = document.getElementById('existingDoctorBlock');
            
            if (this.value === 'existing') {
                if (newBlock) newBlock.classList.add('d-none');
                if (existingBlock) existingBlock.classList.remove('d-none');
            } else {
                if (newBlock) newBlock.classList.remove('d-none');
                if (existingBlock) existingBlock.classList.add('d-none');
            }
        });
    }
    
    // Form submit validation
    doctorForm.addEventListener('submit', function(e) {
        let isValid = true;
        const mode = doctorMode ? doctorMode.value : 'new';
        
        if (mode === 'existing') {
            // Validate existing doctor
            if (!existingDoctorId || !existingDoctorId.value.trim()) {
                showError(existingDoctorId, 'Please enter a Doctor ID');
                isValid = false;
            } else if (existingDoctorId.value.trim() && !/^\d+$/.test(existingDoctorId.value)) {
                showError(existingDoctorId, 'Doctor ID must be a number');
                isValid = false;
            }
            
            // Check if time inputs are disabled and warn
            if (startTime && startTime.disabled) {
                if (!confirm('This doctor already has time slots configured. Submit without adding new time slots?')) {
                    isValid = false;
                }
            }
        } else {
            // Validate new doctor fields
            if (nameInput && !nameInput.value.trim()) {
                showError(nameInput, 'Doctor name is required');
                isValid = false;
            } else if (nameInput && !isValidName(nameInput.value)) {
                showError(nameInput, 'Please enter a valid name');
                isValid = false;
            }
            
            if (emailInput && !emailInput.value.trim()) {
                showError(emailInput, 'Email address is required');
                isValid = false;
            } else if (emailInput && !isValidEmail(emailInput.value)) {
                showError(emailInput, 'Please enter a valid email address');
                isValid = false;
            }
            
            if (qualificationInput && !qualificationInput.value.trim()) {
                showError(qualificationInput, 'Qualification is required');
                isValid = false;
            }
            
            if (specializationSelect && !specializationSelect.value) {
                showError(specializationSelect, 'Please select a specialization');
                isValid = false;
            }
        }
        
        // Common validations
        if (consultationFee && !consultationFee.value.trim()) {
            showError(consultationFee, 'Consultation fee is required');
            isValid = false;
        } else if (consultationFee && parseFloat(consultationFee.value) < 0) {
            showError(consultationFee, 'Consultation fee cannot be negative');
            isValid = false;
        }
        
        if (startTime && !startTime.value) {
            showError(startTime, 'Start time is required');
            isValid = false;
        }
        
        if (endTime && !endTime.value) {
            showError(endTime, 'End time is required');
            isValid = false;
        }
        
        if (startTime && endTime && startTime.value && endTime.value && startTime.value >= endTime.value) {
            showError(endTime, 'End time must be after start time');
            isValid = false;
        }
        
        // Check for time conflict with existing slots
        const timeConflictWarning = document.getElementById('timeConflictWarning');
        if (timeConflictWarning && timeConflictWarning.style.display === 'block') {
            showToast('Please resolve time conflicts before submitting', 'error');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fix the errors in the form', 'error');
        }
    });
}

// ============================================
// Nurse Form Validation
// ============================================

function initNurseFormValidation() {
    const nurseForm = document.querySelector('#addNurse form');
    if (!nurseForm) return;
    
    const nameInput = nurseForm.querySelector('input[name="name"]');
    const emailInput = nurseForm.querySelector('input[name="email"]');
    const qualificationInput = nurseForm.querySelector('input[name="qualification"]');
    const experienceInput = nurseForm.querySelector('input[name="experience_years"]');
    const designationSelect = nurseForm.querySelector('select[name="designation"]');
    const phoneInput = nurseForm.querySelector('input[name="phone"]');
    const dobInput = nurseForm.querySelector('input[name="dob"]');
    const shiftSelect = nurseForm.querySelector('select[name="shift"]');
    
    // Real-time validations
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Nurse name is required');
            } else if (!isValidName(this.value)) {
                showError(this, 'Please enter a valid name');
            } else {
                clearError(this);
            }
        });
    }
    
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Email address is required');
            } else if (!isValidEmail(this.value)) {
                showError(this, 'Please enter a valid email address');
            } else {
                clearError(this);
            }
        });
    }
    
    if (qualificationInput) {
        qualificationInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Qualification is required');
            } else if (this.value.trim().length < 3) {
                showError(this, 'Please enter a valid qualification');
            } else {
                clearError(this);
            }
        });
    }
    
    if (experienceInput) {
        experienceInput.addEventListener('input', function() {
            const value = parseInt(this.value);
            if (this.value.trim() && (isNaN(value) || value < 0 || value > 50)) {
                showError(this, 'Please enter valid experience (0-50 years)');
            } else {
                clearError(this);
            }
        });
    }
    
    if (designationSelect) {
        designationSelect.addEventListener('change', function() {
            if (!this.value) {
                showError(this, 'Please select a department');
            } else {
                clearError(this);
            }
        });
    }
    
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Phone number is required');
            } else if (!isValidPhone(this.value)) {
                showError(this, 'Please enter a valid 10-digit phone number');
            } else {
                clearError(this);
            }
        });
    }
    
    if (dobInput) {
        dobInput.addEventListener('change', function() {
            if (this.value) {
                const dob = new Date(this.value);
                const today = new Date();
                let age = today.getFullYear() - dob.getFullYear();
                const m = today.getMonth() - dob.getMonth();
                if (m < 0 || (m === 0 && today.getDate() < dob.getDate())) age--;
                
                if (age < 18) {
                    showError(this, 'Nurse must be at least 18 years old');
                } else if (age > 70) {
                    showError(this, 'Please verify age (over 70)');
                } else {
                    clearError(this);
                }
            }
        });
    }
    
    if (shiftSelect) {
        shiftSelect.addEventListener('change', function() {
            if (!this.value) {
                showError(this, 'Please select a shift');
            } else {
                clearError(this);
            }
        });
    }
    
    // Form submit validation
    nurseForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        if (nameInput && !nameInput.value.trim()) {
            showError(nameInput, 'Nurse name is required');
            isValid = false;
        }
        
        if (emailInput && !emailInput.value.trim()) {
            showError(emailInput, 'Email address is required');
            isValid = false;
        } else if (emailInput && !isValidEmail(emailInput.value)) {
            showError(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        if (qualificationInput && !qualificationInput.value.trim()) {
            showError(qualificationInput, 'Qualification is required');
            isValid = false;
        }
        
        if (designationSelect && !designationSelect.value) {
            showError(designationSelect, 'Please select a department');
            isValid = false;
        }
        
        if (phoneInput && !phoneInput.value.trim()) {
            showError(phoneInput, 'Phone number is required');
            isValid = false;
        } else if (phoneInput && !isValidPhone(phoneInput.value)) {
            showError(phoneInput, 'Please enter a valid phone number');
            isValid = false;
        }
        
        if (shiftSelect && !shiftSelect.value) {
            showError(shiftSelect, 'Please select a shift');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fill all required fields correctly', 'error');
        }
    });
}

// ============================================
// Receptionist Form Validation
// ============================================
// ============================================
// Receptionist Form Validation
// ============================================

function initReceptionistFormValidation() {
    const receptionistForm = document.getElementById('receptionistForm');
    if (!receptionistForm) return;
    
    // Get all form fields
    const nameInput = receptionistForm.querySelector('input[name="name"]');
    const emailInput = receptionistForm.querySelector('input[name="email"]');
    const phoneInput = receptionistForm.querySelector('input[name="phone"]');
    const qualificationInput = receptionistForm.querySelector('input[name="qualification"]');
    const experienceInput = receptionistForm.querySelector('input[name="experience_years"]');
    const profileImageInput = receptionistForm.querySelector('input[name="profile_image"]');
    const addressTextarea = receptionistForm.querySelector('textarea[name="address"]');
    const shiftSelect = receptionistForm.querySelector('select[name="shift"]');
    
    // Name validation - letters, spaces, dots, hyphens only
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            const nameRegex = /^[a-zA-Z\s\.\-']+$/;
            if (!this.value.trim()) {
                showErrorForField(this, 'Full name is required');
            } else if (!nameRegex.test(this.value)) {
                showErrorForField(this, 'Please enter a valid name (letters only)');
            } else if (this.value.trim().length < 3) {
                showErrorForField(this, 'Name must be at least 3 characters');
            } else {
                clearErrorForField(this);
            }
        });
        
        nameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Full name is required');
            }
        });
    }
    
    // Email validation
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
            if (!this.value.trim()) {
                showErrorForField(this, 'Email address is required');
            } else if (!emailRegex.test(this.value)) {
                showErrorForField(this, 'Please enter a valid email address (e.g., name@example.com)');
            } else {
                clearErrorForField(this);
            }
        });
        
        emailInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Email address is required');
            }
        });
    }
    
    // Phone validation - 10 digits only, starting with 6-9
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            if (!this.value.trim()) {
                showErrorForField(this, 'Phone number is required');
            } else if (!phoneRegex.test(this.value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
        
        phoneInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Phone number is required');
            }
        });
    }
    
    // Qualification validation (optional but if provided should be valid)
    if (qualificationInput) {
        qualificationInput.addEventListener('input', function() {
            if (this.value.trim() && this.value.trim().length < 2) {
                showErrorForField(this, 'Please enter a valid qualification');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Experience validation - must be between 0-50
    if (experienceInput) {
        experienceInput.addEventListener('input', function() {
            const value = parseInt(this.value);
            if (this.value.trim()) {
                if (isNaN(value)) {
                    showErrorForField(this, 'Please enter a valid number');
                } else if (value < 0) {
                    showErrorForField(this, 'Experience cannot be negative');
                } else if (value > 50) {
                    showErrorForField(this, 'Experience cannot exceed 50 years');
                } else {
                    clearErrorForField(this);
                }
            } else {
                clearErrorForField(this); // Optional field
            }
        });
    }
    
    // Profile Image validation
    if (profileImageInput) {
        profileImageInput.addEventListener('change', function() {
            if (this.files && this.files[0]) {
                const file = this.files[0];
                const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif'];
                const maxSize = 8 * 1024 * 1024; // 2MB
                
                if (!allowedTypes.includes(file.type)) {
                    showErrorForField(this, 'Please upload a valid image file (JPG, PNG, GIF)');
                    this.value = '';
                } else if (file.size > maxSize) {
                    showErrorForField(this, 'Image size should be less than 10MB');
                    this.value = '';
                } else {
                    clearErrorForField(this);
                }
            }
        });
    }
    
    // Shift validation
    if (shiftSelect) {
        shiftSelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a shift');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Form submit validation
    receptionistForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Validate Name
        if (nameInput && !nameInput.value.trim()) {
            showErrorForField(nameInput, 'Full name is required');
            isValid = false;
        }
        
        // Validate Email
        const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
        if (emailInput && !emailInput.value.trim()) {
            showErrorForField(emailInput, 'Email address is required');
            isValid = false;
        } else if (emailInput && !emailRegex.test(emailInput.value)) {
            showErrorForField(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        // Validate Phone
        const phoneRegex = /^[6-9]\d{9}$/;
        if (phoneInput && !phoneInput.value.trim()) {
            showErrorForField(phoneInput, 'Phone number is required');
            isValid = false;
        } else if (phoneInput && !phoneRegex.test(phoneInput.value)) {
            showErrorForField(phoneInput, 'Please enter a valid 10-digit mobile number');
            isValid = false;
        }
        
        // Validate Shift
        if (shiftSelect && !shiftSelect.value) {
            showErrorForField(shiftSelect, 'Please select a shift');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            // Show toast message
            if (window.FormValidator && window.FormValidator.showToast) {
                window.FormValidator.showToast('Please fill all required fields correctly', 'error');
            } else {
                alert('Please fill all required fields correctly');
            }
        }
    });
}

// Helper functions for showing/hiding errors
function showErrorForField(input, message) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    input.classList.add('is-invalid');
    input.classList.remove('is-valid');
    
    const errorDiv = formGroup.querySelector('.error-message');
    if (errorDiv) {
        const errorSpan = errorDiv.querySelector('.error-text');
        if (errorSpan) {
            errorSpan.textContent = message;
        } else {
            errorDiv.innerHTML = `<i class="fas fa-exclamation-circle me-1"></i>${message}`;
        }
        errorDiv.style.display = 'flex';
        errorDiv.style.alignItems = 'center';
    }
}

function clearErrorForField(input) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    input.classList.remove('is-invalid');
    input.classList.add('is-valid');
    
    const errorDiv = formGroup.querySelector('.error-message');
    if (errorDiv) {
        errorDiv.style.display = 'none';
    }
}

// Initialize when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initReceptionistFormValidation();
});

// ============================================
// Pharmacist Form Validation
// ============================================
// ============================================
// Pharmacist Form Validation
// ============================================

function initPharmacistFormValidation() {
    const pharmacistForm = document.getElementById('pharmacistForm');
    if (!pharmacistForm) return;
    
    // Get form fields
    const pharmacySelect = pharmacistForm.querySelector('select[name="pharmacy_id"]');
    const nameInput = pharmacistForm.querySelector('input[name="name"]');
    const emailInput = pharmacistForm.querySelector('input[name="email"]');
    const phoneInput = pharmacistForm.querySelector('input[name="phone"]');
    const licenseInput = pharmacistForm.querySelector('input[name="license_number"]');
    
    // Pharmacy selection validation
    if (pharmacySelect) {
        pharmacySelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a pharmacy');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Name validation
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            const nameRegex = /^[a-zA-Z\s\.\-']+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Pharmacist name is required');
            } else if (value.length < 3) {
                showErrorForField(this, 'Name must be at least 3 characters');
            } else if (value.length > 100) {
                showErrorForField(this, 'Name cannot exceed 100 characters');
            } else if (!nameRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid name (letters, spaces, dots, hyphens only)');
            } else {
                clearErrorForField(this);
            }
        });
        
        nameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Pharmacist name is required');
            }
        });
    }
    
    // Email validation
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Email address is required');
            } else if (!emailRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid email address (e.g., name@example.com)');
            } else if (value.length > 100) {
                showErrorForField(this, 'Email cannot exceed 100 characters');
            } else {
                clearErrorForField(this);
                // Check for duplicate email
                checkDuplicateEmail(value, 'pharmacist');
            }
        });
        
        emailInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Email address is required');
            }
        });
    }
    
    // Phone validation (optional field)
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            const value = this.value.trim();
            
            if (value && !phoneRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // License number validation (optional)
    if (licenseInput) {
        licenseInput.addEventListener('input', function() {
            const value = this.value.trim();
            
            if (value) {
                // License number format: at least 3 characters, alphanumeric with hyphens/underscores
                const licenseRegex = /^[a-zA-Z0-9\-_]+$/;
                if (value.length < 3) {
                    showErrorForField(this, 'License number must be at least 3 characters');
                } else if (!licenseRegex.test(value)) {
                    showErrorForField(this, 'License number can only contain letters, numbers, hyphens, and underscores');
                } else if (value.length > 50) {
                    showErrorForField(this, 'License number cannot exceed 50 characters');
                } else {
                    clearErrorForField(this);
                }
            } else {
                clearErrorForField(this); // Optional field
            }
        });
    }
    
    // Form submit validation
    pharmacistForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Validate Pharmacy
        if (!pharmacySelect || !pharmacySelect.value) {
            showErrorForField(pharmacySelect, 'Please select a pharmacy');
            isValid = false;
        }
        
        // Validate Name
        const nameRegex = /^[a-zA-Z\s\.\-']+$/;
        if (!nameInput || !nameInput.value.trim()) {
            showErrorForField(nameInput, 'Pharmacist name is required');
            isValid = false;
        } else if (nameInput.value.trim().length < 3) {
            showErrorForField(nameInput, 'Name must be at least 3 characters');
            isValid = false;
        } else if (!nameRegex.test(nameInput.value.trim())) {
            showErrorForField(nameInput, 'Please enter a valid name');
            isValid = false;
        }
        
        // Validate Email
        const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
        if (!emailInput || !emailInput.value.trim()) {
            showErrorForField(emailInput, 'Email address is required');
            isValid = false;
        } else if (!emailRegex.test(emailInput.value.trim())) {
            showErrorForField(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        // Validate Phone (if provided)
        if (phoneInput && phoneInput.value.trim()) {
            const phoneRegex = /^[6-9]\d{9}$/;
            if (!phoneRegex.test(phoneInput.value.trim())) {
                showErrorForField(phoneInput, 'Please enter a valid 10-digit mobile number');
                isValid = false;
            }
        }
        
        // Validate License (if provided)
        if (licenseInput && licenseInput.value.trim()) {
            const licenseRegex = /^[a-zA-Z0-9\-_]+$/;
            if (licenseInput.value.trim().length < 3) {
                showErrorForField(licenseInput, 'License number must be at least 3 characters');
                isValid = false;
            } else if (!licenseRegex.test(licenseInput.value.trim())) {
                showErrorForField(licenseInput, 'License number contains invalid characters');
                isValid = false;
            }
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fix the errors in the form', 'error');
        }
    });
}

// Reset/Clear pharmacist form
function resetPharmacistForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const pharmacistForm = document.getElementById('pharmacistForm');
        if (pharmacistForm) {
            pharmacistForm.reset();
            
            // Clear all error messages
            const errorMessages = pharmacistForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = pharmacistForm.querySelectorAll('.form-control, .form-select');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}

// Check for duplicate email (reusable function)
let emailCheckTimeout;

function checkDuplicateEmail(email, userType) {
    // Clear previous timeout
    if (emailCheckTimeout) {
        clearTimeout(emailCheckTimeout);
    }
    
    const hospitalId = document.querySelector('input[name="hospital_id"]')?.value;
    
    if (!email || email.length < 5 || !hospitalId) {
        return;
    }
    
    // Debounce the API call
    emailCheckTimeout = setTimeout(() => {
        fetch('CheckUserExistsServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                'action': 'checkEmail',
                'hospital_id': hospitalId,
                'email': email,
                'user_type': userType
            })
        })
        .then(response => response.json())
        .then(data => {
            const emailInput = document.querySelector(`input[name="email"]`);
            if (data.exists && emailInput && emailInput.value.trim() === email) {
                showErrorForField(emailInput, 'A user with this email already exists. Please use a different email address');
            } else if (emailInput && emailInput.value.trim() === email) {
                clearErrorForField(emailInput);
            }
        })
        .catch(error => {
            console.error('Error checking email:', error);
        });
    }, 500);
}

// Initialize pharmacist form validation when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initPharmacistFormValidation();
});

// ============================================
// Pharmacy Form Validation
// ============================================

function initPharmacyFormValidation() {
    const pharmacyForm = document.getElementById('pharmacyForm');
    if (!pharmacyForm) return;
    
    // Get form fields
    const pharmacyName = document.getElementById('pharmacyName');
    const pharmacyLocation = document.getElementById('pharmacyLocation');
    
    // Pharmacy Name validation
    if (pharmacyName) {
        pharmacyName.addEventListener('input', function() {
            const name = this.value.trim();
            
            if (!name) {
                showErrorForField(this, 'Pharmacy name is required');
            } else if (name.length < 3) {
                showErrorForField(this, 'Pharmacy name must be at least 3 characters');
            } else if (name.length > 100) {
                showErrorForField(this, 'Pharmacy name cannot exceed 100 characters');
            } else if (!/^[a-zA-Z0-9\s\-&'.]+$/.test(name)) {
                showErrorForField(this, 'Pharmacy name can only contain letters, numbers, spaces, and basic punctuation');
            } else {
                clearErrorForField(this);
                // Check for duplicate pharmacy name via AJAX
                checkDuplicatePharmacy(name);
            }
        });
        
        pharmacyName.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Pharmacy name is required');
            }
        });
    }
    
    // Pharmacy Location validation
    if (pharmacyLocation) {
        pharmacyLocation.addEventListener('input', function() {
            const location = this.value.trim();
            
            if (!location) {
                showErrorForField(this, 'Location is required');
            } else if (location.length < 5) {
                showErrorForField(this, 'Please provide a complete location (at least 5 characters)');
            } else if (location.length > 200) {
                showErrorForField(this, 'Location cannot exceed 200 characters');
            } else {
                clearErrorForField(this);
            }
        });
        
        pharmacyLocation.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Location is required');
            }
        });
    }
    
    // Form submit validation
    pharmacyForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Validate Pharmacy Name
        if (!pharmacyName || !pharmacyName.value.trim()) {
            showErrorForField(pharmacyName, 'Pharmacy name is required');
            isValid = false;
        } else if (pharmacyName.value.trim().length < 3) {
            showErrorForField(pharmacyName, 'Pharmacy name must be at least 3 characters');
            isValid = false;
        }
        
        // Validate Location
        if (!pharmacyLocation || !pharmacyLocation.value.trim()) {
            showErrorForField(pharmacyLocation, 'Location is required');
            isValid = false;
        } else if (pharmacyLocation.value.trim().length < 5) {
            showErrorForField(pharmacyLocation, 'Please provide a complete location');
            isValid = false;
        }
        
        // Check if duplicate check is pending
        if (window.isCheckingDuplicate) {
            showToast('Please wait, checking pharmacy name availability...', 'warning');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fill all required fields correctly', 'error');
        }
    });
}

// Duplicate pharmacy name check via AJAX
let duplicateCheckTimeout;
let isCheckingDuplicate = false;

function checkDuplicatePharmacy(pharmacyName) {
    // Clear previous timeout
    if (duplicateCheckTimeout) {
        clearTimeout(duplicateCheckTimeout);
    }
    
   
    const hospitalId = document.querySelector('input[name="hospital_id"]')?.value;
    
    if (!pharmacyName || pharmacyName.length < 3 || !hospitalId) {
        return;
    }
    
    // Show checking indicator
    isCheckingDuplicate = true;
    const submitBtn = document.querySelector('#pharmacyForm button[type="submit"]');
    if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Checking...';
    }
    
    // Debounce the API call
    duplicateCheckTimeout = setTimeout(() => {
        fetch('CheckPharmacyServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                'action': 'checkPharmacyName',
                'hospital_id': hospitalId,
                'pharmacy_name': pharmacyName
            })
        })
        .then(response => response.json())
        .then(data => {
            isCheckingDuplicate = false;
            
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Create Pharmacy';
            }
            
            const nameInput = document.getElementById('pharmacyName');
            if (data.exists) {
                showErrorForField(nameInput, 'A pharmacy with this name already exists. Please use a different name');
            } else if (nameInput && nameInput.value.trim() === pharmacyName) {
                // Only clear error if the name hasn't changed during check
                clearErrorForField(nameInput);
            }
        })
        .catch(error => {
            console.error('Error checking pharmacy name:', error);
            isCheckingDuplicate = false;
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Create Pharmacy';
            }
        });
    }, 500); // Wait 500ms after user stops typing
}

// Reset/Clear form function
function resetPharmacyForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const pharmacyForm = document.getElementById('pharmacyForm');
        if (pharmacyForm) {
            pharmacyForm.reset();
            
            // Clear all error messages
            const errorMessages = pharmacyForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = pharmacyForm.querySelectorAll('.form-control');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}

// Initialize pharmacy form validation when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initPharmacyFormValidation();
});
// ============================================
// Pharmacy Biller Form Validation
// ============================================

// ============================================
// Pharmacy Biller Form Validation
// ============================================

function initPharmacyBillerFormValidation() {
    const billerForm = document.getElementById('pharmacyBillerForm');
    if (!billerForm) return;
    
    // Get form fields
    const pharmacySelect = billerForm.querySelector('select[name="pharmacy_id"]');
    const nameInput = billerForm.querySelector('input[name="name"]');
    const emailInput = billerForm.querySelector('input[name="email"]');
    const phoneInput = billerForm.querySelector('input[name="phone"]');
    const employeeIdInput = billerForm.querySelector('input[name="employee_id"]');
    
    // Check if pharmacies exist
    const hasPharmacies = pharmacySelect && pharmacySelect.options.length > 1; // >1 because first option is "Select Pharmacy"
    
    // Pharmacy selection validation
    if (pharmacySelect) {
        pharmacySelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a pharmacy');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Name validation
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            const nameRegex = /^[a-zA-Z\s\.\-']+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Biller name is required');
            } else if (value.length < 3) {
                showErrorForField(this, 'Name must be at least 3 characters');
            } else if (value.length > 100) {
                showErrorForField(this, 'Name cannot exceed 100 characters');
            } else if (!nameRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid name (letters, spaces, dots, hyphens only)');
            } else {
                clearErrorForField(this);
            }
        });
        
        nameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Biller name is required');
            }
        });
    }
    
    // Email validation with duplicate check
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Email address is required');
            } else if (!emailRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid email address (e.g., name@example.com)');
            } else if (value.length > 100) {
                showErrorForField(this, 'Email cannot exceed 100 characters');
            } else {
                clearErrorForField(this);
                // Check for duplicate email
                checkBillerDuplicateEmail(value);
            }
        });
        
        emailInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Email address is required');
            }
        });
    }
    
    // Phone validation (optional)
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            const value = this.value.trim();
            
            if (value && !phoneRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Employee ID validation (optional)
    if (employeeIdInput) {
        employeeIdInput.addEventListener('input', function() {
            const value = this.value.trim();
            const employeeIdRegex = /^[a-zA-Z0-9\-_]+$/;
            
            if (value) {
                if (value.length < 2) {
                    showErrorForField(this, 'Employee ID must be at least 2 characters');
                } else if (!employeeIdRegex.test(value)) {
                    showErrorForField(this, 'Employee ID can only contain letters, numbers, hyphens, and underscores');
                } else if (value.length > 50) {
                    showErrorForField(this, 'Employee ID cannot exceed 50 characters');
                } else {
                    clearErrorForField(this);
                }
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Form submit validation
    billerForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Check if pharmacies exist
        if (!hasPharmacies) {
            showToast('No pharmacies available. Please add a pharmacy first.', 'error');
            e.preventDefault();
            return false;
        }
        
        // Validate Pharmacy
        if (!pharmacySelect || !pharmacySelect.value) {
            showErrorForField(pharmacySelect, 'Please select a pharmacy');
            isValid = false;
        }
        
        // Validate Name
        const nameRegex = /^[a-zA-Z\s\.\-']+$/;
        if (!nameInput || !nameInput.value.trim()) {
            showErrorForField(nameInput, 'Biller name is required');
            isValid = false;
        } else if (nameInput.value.trim().length < 3) {
            showErrorForField(nameInput, 'Name must be at least 3 characters');
            isValid = false;
        } else if (!nameRegex.test(nameInput.value.trim())) {
            showErrorForField(nameInput, 'Please enter a valid name');
            isValid = false;
        }
        
        // Validate Email
        const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
        if (!emailInput || !emailInput.value.trim()) {
            showErrorForField(emailInput, 'Email address is required');
            isValid = false;
        } else if (!emailRegex.test(emailInput.value.trim())) {
            showErrorForField(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        // Validate Phone (if provided)
        if (phoneInput && phoneInput.value.trim()) {
            const phoneRegex = /^[6-9]\d{9}$/;
            if (!phoneRegex.test(phoneInput.value.trim())) {
                showErrorForField(phoneInput, 'Please enter a valid 10-digit mobile number');
                isValid = false;
            }
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fix the errors in the form', 'error');
        }
    });
}

// Duplicate email check for biller
let billerEmailCheckTimeout;

function checkBillerDuplicateEmail(email) {
    // Clear previous timeout
    if (billerEmailCheckTimeout) {
        clearTimeout(billerEmailCheckTimeout);
    }
    
    const hospitalId = document.querySelector('input[name="hospital_id"]')?.value;
    
    if (!email || email.length < 5 || !hospitalId) {
        return;
    }
    
    // Show checking indicator
    const submitBtn = document.getElementById('submitBillerBtn');
    
    // Debounce the API call
    billerEmailCheckTimeout = setTimeout(() => {
        if (submitBtn) {
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Checking...';
        }
        
        fetch('CheckBillerEmailServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                'action': 'checkBillerEmail',
                'hospital_id': hospitalId,
                'email': email
            })
        })
        .then(response => response.json())
        .then(data => {
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Add Pharmacy Biller';
            }
            
            const emailInput = document.querySelector('#pharmacyBillerForm input[name="email"]');
            if (data.exists && emailInput && emailInput.value.trim() === email) {
                showErrorForField(emailInput, 'A biller with this email already exists in this hospital. Please use a different email address');
            } else if (emailInput && emailInput.value.trim() === email) {
                clearErrorForField(emailInput);
            }
        })
        .catch(error => {
            console.error('Error checking email:', error);
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Add Pharmacy Biller';
            }
        });
    }, 500);
}

// Reset/Clear pharmacy biller form
function resetPharmacyBillerForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const billerForm = document.getElementById('pharmacyBillerForm');
        if (billerForm) {
            billerForm.reset();
            
            // Clear all error messages
            const errorMessages = billerForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = billerForm.querySelectorAll('.form-control, .form-select');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}

// Initialize pharmacy biller form validation when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initPharmacyBillerFormValidation();
});


// ============================================
// Lab Form Validation
// ============================================

function initLabFormValidation() {
    const labForm = document.getElementById('labForm');
    if (!labForm) return;
    
    // Get form fields
    const labNameInput = labForm.querySelector('input[name="lab_name"]');
    const locationInput = labForm.querySelector('input[name="location"]');
    const labTypeSelect = labForm.querySelector('select[name="lab_type"]');
    const contactInput = labForm.querySelector('input[name="contact_number"]');
    const descriptionTextarea = labForm.querySelector('textarea[name="description"]');
    
    // Lab Name validation
    if (labNameInput) {
        labNameInput.addEventListener('input', function() {
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Lab name is required');
            } else if (value.length < 3) {
                showErrorForField(this, 'Lab name must be at least 3 characters');
            } else if (value.length > 100) {
                showErrorForField(this, 'Lab name cannot exceed 100 characters');
            } else if (!/^[a-zA-Z0-9\s\-&',.]+$/.test(value)) {
                showErrorForField(this, 'Lab name can only contain letters, numbers, spaces, and basic punctuation');
            } else {
                clearErrorForField(this);
                // Check for duplicate lab name
                checkDuplicateLabName(value);
            }
        });
        
        labNameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Lab name is required');
            }
        });
    }
    
    // Location validation
    if (locationInput) {
        locationInput.addEventListener('input', function() {
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Location is required');
            } else if (value.length < 5) {
                showErrorForField(this, 'Please provide a complete location (at least 5 characters)');
            } else if (value.length > 200) {
                showErrorForField(this, 'Location cannot exceed 200 characters');
            } else {
                clearErrorForField(this);
            }
        });
        
        locationInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Location is required');
            }
        });
    }
    
    // Lab Type validation (optional)
    if (labTypeSelect) {
        labTypeSelect.addEventListener('change', function() {
            if (this.value) {
                clearErrorForField(this);
            }
        });
    }
    
    // Contact number validation (optional)
    if (contactInput) {
        contactInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            const value = this.value.trim();
            
            if (value && !phoneRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Description validation (optional - just check length)
    if (descriptionTextarea) {
        descriptionTextarea.addEventListener('input', function() {
            const value = this.value.trim();
            
            if (value && value.length > 500) {
                showErrorForField(this, 'Description cannot exceed 500 characters');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Form submit validation
    labForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Validate Lab Name
        if (!labNameInput || !labNameInput.value.trim()) {
            showErrorForField(labNameInput, 'Lab name is required');
            isValid = false;
        } else if (labNameInput.value.trim().length < 3) {
            showErrorForField(labNameInput, 'Lab name must be at least 3 characters');
            isValid = false;
        }
        
        // Validate Location
        if (!locationInput || !locationInput.value.trim()) {
            showErrorForField(locationInput, 'Location is required');
            isValid = false;
        } else if (locationInput.value.trim().length < 5) {
            showErrorForField(locationInput, 'Please provide a complete location');
            isValid = false;
        }
        
        // Validate Contact (if provided)
        if (contactInput && contactInput.value.trim()) {
            const phoneRegex = /^[6-9]\d{9}$/;
            if (!phoneRegex.test(contactInput.value.trim())) {
                showErrorForField(contactInput, 'Please enter a valid 10-digit contact number');
                isValid = false;
            }
        }
        
        // Check if duplicate check is pending
        if (window.isCheckingDuplicateLab) {
            showToast('Please wait, checking lab name availability...', 'warning');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fill all required fields correctly', 'error');
        }
    });
}

// Duplicate lab name check via AJAX
let duplicateLabCheckTimeout;
let isCheckingDuplicateLab = false;

function checkDuplicateLabName(labName) {
    // Clear previous timeout
    if (duplicateLabCheckTimeout) {
        clearTimeout(duplicateLabCheckTimeout);
    }
    
    const hospitalId = document.querySelector('input[name="hospital_id"]')?.value;
    
    if (!labName || labName.length < 3 || !hospitalId) {
        return;
    }
    
    // Show checking indicator
    isCheckingDuplicateLab = true;
    const submitBtn = document.getElementById('submitLabBtn');
    if (submitBtn) {
        submitBtn.disabled = true;
        submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Checking...';
    }
    
    // Debounce the API call
    duplicateLabCheckTimeout = setTimeout(() => {
        fetch('CheckLabServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                'action': 'checkLabName',
                'hospital_id': hospitalId,
                'lab_name': labName
            })
        })
        .then(response => response.json())
        .then(data => {
            isCheckingDuplicateLab = false;
            
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Create Lab';
            }
            
            const nameInput = document.querySelector('#labForm input[name="lab_name"]');
            if (data.exists && nameInput && nameInput.value.trim() === labName) {
                showErrorForField(nameInput, 'A lab with this name already exists. Please use a different name');
            } else if (nameInput && nameInput.value.trim() === labName) {
                clearErrorForField(nameInput);
            }
        })
        .catch(error => {
            console.error('Error checking lab name:', error);
            isCheckingDuplicateLab = false;
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Create Lab';
            }
        });
    }, 500);
}

// Reset/Clear lab form
function resetLabForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const labForm = document.getElementById('labForm');
        if (labForm) {
            labForm.reset();
            
            // Clear all error messages
            const errorMessages = labForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = labForm.querySelectorAll('.form-control, .form-select');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}

// Initialize lab form validation when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initLabFormValidation();
});
// ============================================
// Lab Assistant Form Validation
// ============================================

// ============================================
// Lab Assistant Form Validation
// ============================================

function initLabAssistantFormValidation() {
    const labAssistantForm = document.getElementById('labAssistantForm');
    if (!labAssistantForm) return;
    
    // Get form fields
    const labSelect = labAssistantForm.querySelector('select[name="lab_id"]');
    const nameInput = labAssistantForm.querySelector('input[name="name"]');
    const emailInput = labAssistantForm.querySelector('input[name="email"]');
    const phoneInput = labAssistantForm.querySelector('input[name="phone"]');
    const designationSelect = labAssistantForm.querySelector('select[name="designation"]');
    const qualificationInput = labAssistantForm.querySelector('input[name="qualification"]');
    const experienceInput = labAssistantForm.querySelector('input[name="experience_years"]');
    
    // Check if labs exist
    const hasLabs = labSelect && labSelect.options.length > 1;
    
    // Lab selection validation
    if (labSelect) {
        labSelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a lab');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Name validation
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            const nameRegex = /^[a-zA-Z\s\.\-']+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Lab assistant name is required');
            } else if (value.length < 3) {
                showErrorForField(this, 'Name must be at least 3 characters');
            } else if (value.length > 100) {
                showErrorForField(this, 'Name cannot exceed 100 characters');
            } else if (!nameRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid name (letters, spaces, dots, hyphens only)');
            } else {
                clearErrorForField(this);
            }
        });
        
        nameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Lab assistant name is required');
            }
        });
    }
    
    // Email validation with duplicate check
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Email address is required');
            } else if (!emailRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid email address (e.g., name@example.com)');
            } else if (value.length > 100) {
                showErrorForField(this, 'Email cannot exceed 100 characters');
            } else {
                clearErrorForField(this);
                // Check for duplicate email
                checkLabAssistantDuplicateEmail(value);
            }
        });
        
        emailInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Email address is required');
            }
        });
    }
    
    // Phone validation (optional)
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            const value = this.value.trim();
            
            if (value && !phoneRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Qualification validation (optional - check length)
    if (qualificationInput) {
        qualificationInput.addEventListener('input', function() {
            const value = this.value.trim();
            
            if (value && value.length > 200) {
                showErrorForField(this, 'Qualification cannot exceed 200 characters');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Experience validation (optional)
    if (experienceInput) {
        experienceInput.addEventListener('input', function() {
            const value = parseInt(this.value);
            
            if (this.value.trim()) {
                if (isNaN(value)) {
                    showErrorForField(this, 'Please enter a valid number');
                } else if (value < 0) {
                    showErrorForField(this, 'Experience cannot be negative');
                } else if (value > 50) {
                    showErrorForField(this, 'Experience cannot exceed 50 years');
                } else {
                    clearErrorForField(this);
                }
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Form submit validation
    labAssistantForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Check if labs exist
        if (!hasLabs) {
            showToast('No labs available. Please add a lab first.', 'error');
            e.preventDefault();
            return false;
        }
        
        // Validate Lab
        if (!labSelect || !labSelect.value) {
            showErrorForField(labSelect, 'Please select a lab');
            isValid = false;
        }
        
        // Validate Name
        const nameRegex = /^[a-zA-Z\s\.\-']+$/;
        if (!nameInput || !nameInput.value.trim()) {
            showErrorForField(nameInput, 'Lab assistant name is required');
            isValid = false;
        } else if (nameInput.value.trim().length < 3) {
            showErrorForField(nameInput, 'Name must be at least 3 characters');
            isValid = false;
        } else if (!nameRegex.test(nameInput.value.trim())) {
            showErrorForField(nameInput, 'Please enter a valid name');
            isValid = false;
        }
        
        // Validate Email
        const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
        if (!emailInput || !emailInput.value.trim()) {
            showErrorForField(emailInput, 'Email address is required');
            isValid = false;
        } else if (!emailRegex.test(emailInput.value.trim())) {
            showErrorForField(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        // Validate Phone (if provided)
        if (phoneInput && phoneInput.value.trim()) {
            const phoneRegex = /^[6-9]\d{9}$/;
            if (!phoneRegex.test(phoneInput.value.trim())) {
                showErrorForField(phoneInput, 'Please enter a valid 10-digit mobile number');
                isValid = false;
            }
        }
        
        // Validate Experience (if provided)
        if (experienceInput && experienceInput.value.trim()) {
            const expValue = parseInt(experienceInput.value);
            if (isNaN(expValue) || expValue < 0 || expValue > 50) {
                showErrorForField(experienceInput, 'Please enter valid experience (0-50 years)');
                isValid = false;
            }
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fix the errors in the form', 'error');
        }
    });
}

// Duplicate email check for lab assistant
let labAssistantEmailCheckTimeout;

function checkLabAssistantDuplicateEmail(email) {
    // Clear previous timeout
    if (labAssistantEmailCheckTimeout) {
        clearTimeout(labAssistantEmailCheckTimeout);
    }
    
    const hospitalId = document.querySelector('input[name="hospital_id"]')?.value;
    
    if (!email || email.length < 5 || !hospitalId) {
        return;
    }
    
    // Show checking indicator on submit button
    const submitBtn = document.getElementById('submitLabAssistantBtn');
    
    // Debounce the API call
    labAssistantEmailCheckTimeout = setTimeout(() => {
        if (submitBtn) {
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Checking...';
        }
        
        fetch('CheckLabAssistantEmailServlet', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: new URLSearchParams({
                'action': 'checkLabAssistantEmail',
                'hospital_id': hospitalId,
                'email': email
            })
        })
        .then(response => response.json())
        .then(data => {
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Add Lab Assistant';
            }
            
            const emailInput = document.querySelector('#labAssistantForm input[name="email"]');
            if (data.exists && emailInput && emailInput.value.trim() === email) {
                showErrorForField(emailInput, 'A lab assistant with this email already exists. Please use a different email address');
            } else if (emailInput && emailInput.value.trim() === email) {
                clearErrorForField(emailInput);
            }
        })
        .catch(error => {
            console.error('Error checking email:', error);
            if (submitBtn) {
                submitBtn.disabled = false;
                submitBtn.innerHTML = '<i class="fas fa-save me-2"></i> Add Lab Assistant';
            }
        });
    }, 500);
}

// Reset/Clear lab assistant form
function resetLabAssistantForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const labAssistantForm = document.getElementById('labAssistantForm');
        if (labAssistantForm) {
            labAssistantForm.reset();
            
            // Clear all error messages
            const errorMessages = labAssistantForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = labAssistantForm.querySelectorAll('.form-control, .form-select');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}

// Initialize lab assistant form validation when DOM is ready
document.addEventListener('DOMContentLoaded', function() {
    initLabAssistantFormValidation();
});

// ============================================
// Support Staff Form Validation
// ============================================

document.addEventListener('DOMContentLoaded', function() {
    const supportStaffForm = document.getElementById('supportStaffForm');
    if (!supportStaffForm) return;
    
    // Get form fields
    const nameInput = supportStaffForm.querySelector('input[name="name"]');
    const phoneInput = supportStaffForm.querySelector('input[name="phone"]');
    const roleSelect = supportStaffForm.querySelector('select[name="role"]');
    const shiftSelect = supportStaffForm.querySelector('select[name="shift"]');
    
    // Name validation
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            const nameRegex = /^[a-zA-Z\s\.\-']+$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Staff name is required');
            } else if (value.length < 3) {
                showErrorForField(this, 'Name must be at least 3 characters');
            } else if (!nameRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid name (letters only)');
            } else {
                clearErrorForField(this);
            }
        });
        
        nameInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Staff name is required');
            }
        });
    }
    
    // Phone validation
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            // Remove any non-digit characters
            this.value = this.value.replace(/\D/g, '').slice(0, 10);
            
            const phoneRegex = /^[6-9]\d{9}$/;
            const value = this.value.trim();
            
            if (!value) {
                showErrorForField(this, 'Phone number is required');
            } else if (!phoneRegex.test(value)) {
                showErrorForField(this, 'Please enter a valid 10-digit mobile number starting with 6,7,8, or 9');
            } else {
                clearErrorForField(this);
            }
        });
        
        phoneInput.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showErrorForField(this, 'Phone number is required');
            }
        });
    }
    
    // Role validation
    if (roleSelect) {
        roleSelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a role');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Shift validation
    if (shiftSelect) {
        shiftSelect.addEventListener('change', function() {
            if (!this.value) {
                showErrorForField(this, 'Please select a shift');
            } else {
                clearErrorForField(this);
            }
        });
    }
    
    // Form submit validation
    supportStaffForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        // Validate Name
        const nameRegex = /^[a-zA-Z\s\.\-']+$/;
        if (!nameInput || !nameInput.value.trim()) {
            showErrorForField(nameInput, 'Staff name is required');
            isValid = false;
        } else if (nameInput.value.trim().length < 3) {
            showErrorForField(nameInput, 'Name must be at least 3 characters');
            isValid = false;
        } else if (!nameRegex.test(nameInput.value.trim())) {
            showErrorForField(nameInput, 'Please enter a valid name');
            isValid = false;
        }
        
        // Validate Phone
        const phoneRegex = /^[6-9]\d{9}$/;
        if (!phoneInput || !phoneInput.value.trim()) {
            showErrorForField(phoneInput, 'Phone number is required');
            isValid = false;
        } else if (!phoneRegex.test(phoneInput.value.trim())) {
            showErrorForField(phoneInput, 'Please enter a valid 10-digit mobile number');
            isValid = false;
        }
        
        // Validate Role
        if (!roleSelect || !roleSelect.value) {
            showErrorForField(roleSelect, 'Please select a role');
            isValid = false;
        }
        
        // Validate Shift
        if (!shiftSelect || !shiftSelect.value) {
            showErrorForField(shiftSelect, 'Please select a shift');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fill all required fields correctly', 'error');
        }
    });
});

// Helper functions for showing/hiding errors
function showErrorForField(input, message) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    input.classList.add('is-invalid');
    input.classList.remove('is-valid');
    
    const errorDiv = formGroup.querySelector('.error-message');
    if (errorDiv) {
        const errorSpan = errorDiv.querySelector('.error-text');
        if (errorSpan) {
            errorSpan.textContent = message;
        } else {
            errorDiv.innerHTML = `<i class="fas fa-exclamation-circle me-1"></i>${message}`;
        }
        errorDiv.style.display = 'flex';
        errorDiv.style.alignItems = 'center';
    }
}

function clearErrorForField(input) {
    const formGroup = input.closest('.form-group');
    if (!formGroup) return;
    
    input.classList.remove('is-invalid');
    input.classList.add('is-valid');
    
    const errorDiv = formGroup.querySelector('.error-message');
    if (errorDiv) {
        errorDiv.style.display = 'none';
    }
}

function showToast(message, type = 'success') {
    // Check if toast container exists, create if not
    let toastContainer = document.querySelector('.toast-container');
    if (!toastContainer) {
        toastContainer = document.createElement('div');
        toastContainer.className = 'toast-container position-fixed bottom-0 end-0 p-3';
        toastContainer.style.zIndex = '1100';
        document.body.appendChild(toastContainer);
    }
    
    // Create toast element
    const toast = document.createElement('div');
    toast.className = `toast align-items-center text-white bg-${type === 'success' ? 'success' : 'danger'} border-0`;
    toast.setAttribute('role', 'alert');
    toast.setAttribute('aria-live', 'assertive');
    toast.setAttribute('aria-atomic', 'true');
    
    toast.innerHTML = `
        <div class="d-flex">
            <div class="toast-body">
                <i class="fas ${type === 'success' ? 'fa-check-circle' : 'fa-exclamation-triangle'} me-2"></i>
                ${message}
            </div>
            <button type="button" class="btn-close btn-close-white me-2 m-auto" data-bs-dismiss="toast"></button>
        </div>
    `;
    
    toastContainer.appendChild(toast);
    const bsToast = new bootstrap.Toast(toast, { delay: 3000 });
    bsToast.show();
    
    // Remove toast after hide
    toast.addEventListener('hidden.bs.toast', () => toast.remove());
}

// Reset form function
function resetSupportStaffForm() {
    if (confirm('Are you sure you want to clear the form? All entered data will be lost.')) {
        const supportStaffForm = document.getElementById('supportStaffForm');
        if (supportStaffForm) {
            supportStaffForm.reset();
            
            // Clear all error messages
            const errorMessages = supportStaffForm.querySelectorAll('.error-message');
            errorMessages.forEach(error => {
                error.style.display = 'none';
            });
            
            // Remove validation classes
            const inputs = supportStaffForm.querySelectorAll('.form-control, .form-select');
            inputs.forEach(input => {
                input.classList.remove('is-invalid', 'is-valid');
            });
            
            showToast('Form cleared successfully', 'success');
        }
    }
}


// ============================================
// Room Form Validation
// ============================================

function initRoomFormValidation() {
    const roomForm = document.querySelector('#roomManagement form');
    if (!roomForm) return;
    
    const roomNumberInput = roomForm.querySelector('input[name="room_number"]');
    const roomTypeSelect = roomForm.querySelector('select[name="room_type"]');
    const chargeInput = roomForm.querySelector('input[name="charge_per_day"]');
    const bedCountInput = roomForm.querySelector('input[name="bed_count"]');
    
    // Real-time validations
    if (roomNumberInput) {
        roomNumberInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Room number is required');
            } else if (this.value.trim().length < 1) {
                showError(this, 'Please enter a valid room number');
            } else {
                clearError(this);
            }
        });
    }
    
    if (roomTypeSelect) {
        roomTypeSelect.addEventListener('change', function() {
            if (!this.value) {
                showError(this, 'Please select a room type');
            } else {
                clearError(this);
            }
        });
    }
    
    if (chargeInput) {
        chargeInput.addEventListener('input', function() {
            const value = parseFloat(this.value);
            if (!this.value.trim()) {
                showError(this, 'Charge per day is required');
            } else if (isNaN(value) || value < 0) {
                showError(this, 'Please enter a valid charge amount');
            } else if (value === 0) {
                showError(this, 'Charge per day cannot be zero');
            } else {
                clearError(this);
            }
        });
    }
    
    if (bedCountInput) {
        bedCountInput.addEventListener('input', function() {
            const value = parseInt(this.value);
            if (!this.value.trim()) {
                showError(this, 'Bed count is required');
            } else if (isNaN(value) || value < 1 || value > 50) {
                showError(this, 'Please enter a valid bed count (1-50)');
            } else {
                clearError(this);
            }
        });
    }
    
    // Form submit validation
    roomForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        if (roomNumberInput && !roomNumberInput.value.trim()) {
            showError(roomNumberInput, 'Room number is required');
            isValid = false;
        }
        
        if (roomTypeSelect && !roomTypeSelect.value) {
            showError(roomTypeSelect, 'Please select a room type');
            isValid = false;
        }
        
        if (chargeInput && !chargeInput.value.trim()) {
            showError(chargeInput, 'Charge per day is required');
            isValid = false;
        } else if (chargeInput && parseFloat(chargeInput.value) <= 0) {
            showError(chargeInput, 'Charge per day must be greater than zero');
            isValid = false;
        }
        
        if (bedCountInput && !bedCountInput.value.trim()) {
            showError(bedCountInput, 'Bed count is required');
            isValid = false;
        } else if (bedCountInput && parseInt(bedCountInput.value) < 1) {
            showError(bedCountInput, 'Bed count must be at least 1');
            isValid = false;
        }
        
        // Check for duplicate room number via AJAX (handled by existing code)
        const addBtn = document.getElementById('addRoomBtn');
        if (addBtn && addBtn.disabled) {
            showToast('Room number already exists for this hospital', 'error');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fill all required fields correctly', 'error');
        }
    });
}

// ============================================
// Hospital Profile Form Validation
// ============================================

function initHospitalProfileValidation() {
    const profileForm = document.getElementById('hospitalProfileForm');
    if (!profileForm) return;
    
    const nameInput = profileForm.querySelector('input[name="name"]');
    const phoneInput = profileForm.querySelector('input[name="phone"]');
    const emailInput = profileForm.querySelector('input[name="official_email"]');
    const locationInput = profileForm.querySelector('input[name="location"]');
    
    // Real-time validations
    if (nameInput) {
        nameInput.addEventListener('input', function() {
            if (!this.value.trim()) {
                showError(this, 'Hospital name is required');
            } else if (this.value.trim().length < 3) {
                showError(this, 'Hospital name must be at least 3 characters');
            } else {
                clearError(this);
            }
        });
    }
    
    if (phoneInput) {
        phoneInput.addEventListener('input', function() {
            if (this.value.trim() && !isValidPhone(this.value)) {
                showError(this, 'Please enter a valid 10-digit phone number');
            } else {
                clearError(this);
            }
        });
    }
    
    if (emailInput) {
        emailInput.addEventListener('input', function() {
            if (this.value.trim() && !isValidEmail(this.value)) {
                showError(this, 'Please enter a valid email address');
            } else {
                clearError(this);
            }
        });
    }
    
    if (locationInput) {
        locationInput.addEventListener('input', function() {
            if (this.value.trim() && this.value.trim().length < 5) {
                showError(this, 'Please enter a complete address');
            } else {
                clearError(this);
            }
        });
    }
    
    // Form submit validation
    profileForm.addEventListener('submit', function(e) {
        let isValid = true;
        
        if (nameInput && !nameInput.value.trim()) {
            showError(nameInput, 'Hospital name is required');
            isValid = false;
        } else if (nameInput && nameInput.value.trim().length < 3) {
            showError(nameInput, 'Hospital name must be at least 3 characters');
            isValid = false;
        }
        
        if (phoneInput && phoneInput.value.trim() && !isValidPhone(phoneInput.value)) {
            showError(phoneInput, 'Please enter a valid phone number');
            isValid = false;
        }
        
        if (emailInput && emailInput.value.trim() && !isValidEmail(emailInput.value)) {
            showError(emailInput, 'Please enter a valid email address');
            isValid = false;
        }
        
        if (!isValid) {
            e.preventDefault();
            showToast('Please fix the errors in the form', 'error');
        }
    });
}

// ============================================
// Real-time Validation for All Inputs
// ============================================

function initRealTimeValidation() {
    // Add validation for all required inputs across the page
    const requiredInputs = document.querySelectorAll('[required]');
    
    requiredInputs.forEach(input => {
        // Skip if already has validation or is hidden
        if (input.closest('.d-none') || input.closest('[style*="display: none"]')) {
            return;
        }
        
        // Add blur validation
        input.addEventListener('blur', function() {
            if (!this.value.trim()) {
                showError(this, 'This field is required');
            } else {
                clearError(this);
            }
        });
        
        // Add input validation for specific types
        if (input.type === 'email') {
            input.addEventListener('input', function() {
                if (this.value.trim() && !isValidEmail(this.value)) {
                    showError(this, 'Please enter a valid email address');
                } else if (!this.value.trim()) {
                    showError(this, 'Email is required');
                } else {
                    clearError(this);
                }
            });
        }
        
        if (input.type === 'tel') {
            input.addEventListener('input', function() {
                if (this.value.trim() && !isValidPhone(this.value)) {
                    showError(this, 'Please enter a valid 10-digit phone number');
                } else if (!this.value.trim()) {
                    showError(this, 'Phone number is required');
                } else {
                    clearError(this);
                }
            });
        }
        
        if (input.type === 'number') {
            input.addEventListener('input', function() {
                if (this.value.trim() && (isNaN(parseFloat(this.value)) || parseFloat(this.value) < 0)) {
                    showError(this, 'Please enter a valid positive number');
                } else if (!this.value.trim()) {
                    showError(this, 'This field is required');
                } else {
                    clearError(this);
                }
            });
        }
    });
    
    // Add validation for select elements
    const requiredSelects = document.querySelectorAll('select[required]');
    requiredSelects.forEach(select => {
        select.addEventListener('change', function() {
            if (!this.value) {
                showError(this, 'Please select an option');
            } else {
                clearError(this);
            }
        });
    });
}

// ============================================
// Export validation functions for external use
// ============================================
window.FormValidator = {
    isValidEmail,
    isValidPhone,
    isValidName,
    showError,
    clearError,
    showToast
};