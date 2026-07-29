// ============================================
// HOSPITAL DASHBOARD - COMPLETE VALIDATIONS
// ============================================

(function() {
    'use strict';
    
    // Wait for DOM to be ready
    document.addEventListener('DOMContentLoaded', function() {
        
        // ============================================
        // 1. EMAIL VALIDATION
        // ============================================
        function validateEmail(email) {
            const emailRegex = /^[^\s@]+@([^\s@]+\.)+[^\s@]+$/;
            return emailRegex.test(email);
        }
        
        function showEmailError(inputElement, message) {
            const formGroup = inputElement.closest('.form-group');
            if (!formGroup) return;
            
            let errorDiv = formGroup.querySelector('.email-error');
            
            if (!errorDiv) {
                errorDiv = document.createElement('div');
                errorDiv.className = 'email-error text-danger small mt-1';
                formGroup.appendChild(errorDiv);
            }
            
            errorDiv.innerHTML = `<i class="fas fa-exclamation-circle"></i> ${message}`;
            inputElement.classList.add('is-invalid');
            inputElement.classList.remove('is-valid');
        }
        
        function hideEmailError(inputElement) {
            const formGroup = inputElement.closest('.form-group');
            if (!formGroup) return;
            
            const errorDiv = formGroup.querySelector('.email-error');
            if (errorDiv) errorDiv.remove();
            inputElement.classList.remove('is-invalid');
            inputElement.classList.add('is-valid');
        }
        
        // ============================================
        // 2. PHONE VALIDATION
        // ============================================
        function validatePhone(phone) {
            const phoneRegex = /^[+]?[0-9]{10,15}$/;
            return phoneRegex.test(phone.replace(/\s/g, ''));
        }
        
        function showPhoneError(inputElement) {
            const formGroup = inputElement.closest('.form-group');
            if (!formGroup) return;
            
            let errorDiv = formGroup.querySelector('.phone-error');
            
            if (!errorDiv) {
                errorDiv = document.createElement('div');
                errorDiv.className = 'phone-error text-danger small mt-1';
                formGroup.appendChild(errorDiv);
            }
            
            errorDiv.innerHTML = '<i class="fas fa-exclamation-circle"></i> Please enter a valid phone number (10-15 digits)';
            inputElement.classList.add('is-invalid');
            inputElement.classList.remove('is-valid');
        }
        
        function hidePhoneError(inputElement) {
            const formGroup = inputElement.closest('.form-group');
            if (!formGroup) return;
            
            const errorDiv = formGroup.querySelector('.phone-error');
            if (errorDiv) errorDiv.remove();
            inputElement.classList.remove('is-invalid');
            inputElement.classList.add('is-valid');
        }
        
        // Apply email validation to all email fields
        const emailFields = document.querySelectorAll('input[type="email"]');
        emailFields.forEach(field => {
            field.addEventListener('blur', function() {
                const email = this.value.trim();
                if (email && !validateEmail(email)) {
                    showEmailError(this, 'Please enter a valid email address (e.g., name@domain.com)');
                } else if (email) {
                    hideEmailError(this);
                }
            });
            
            field.addEventListener('input', function() {
                const email = this.value.trim();
                if (email && validateEmail(email)) {
                    hideEmailError(this);
                }
            });
        });
        
        // Apply phone validation to all phone fields
        const phoneFields = document.querySelectorAll('input[type="tel"], input[name="phone"]');
        phoneFields.forEach(field => {
            field.addEventListener('blur', function() {
                const phone = this.value.trim();
                if (phone && !validatePhone(phone)) {
                    showPhoneError(this);
                } else if (phone) {
                    hidePhoneError(this);
                }
            });
            
            field.addEventListener('input', function() {
                const phone = this.value.trim();
                if (phone && validatePhone(phone)) {
                    hidePhoneError(this);
                }
            });
        });
        
        // ============================================
        // 3. DOCTOR FORM VALIDATION
        // ============================================
        const doctorForm = document.getElementById('doctorForm');
        if (doctorForm) {
            doctorForm.addEventListener('submit', function(e) {
                const mode = document.getElementById('doctorMode');
                if (!mode) return;
                
                let isValid = true;
                let errorMessage = '';
                
                // Consultation fee validation
                const feeField = this.querySelector('input[name="consultation_fee"]');
                if (feeField && (!feeField.value || parseFloat(feeField.value) <= 0)) {
                    errorMessage = 'Please enter a valid consultation fee';
                    isValid = false;
                }
                
                // Time slot validation
                const startTime = document.getElementById('startTime');
                const endTime = document.getElementById('endTime');
                
                if (startTime && endTime && startTime.value && endTime.value) {
                    if (startTime.value >= endTime.value) {
                        errorMessage = 'End time must be after start time';
                        isValid = false;
                    }
                }
                
                // Check for time conflicts
                const timeConflictWarning = document.getElementById('timeConflictWarning');
                if (timeConflictWarning && timeConflictWarning.style.display === 'block') {
                    errorMessage = 'Please resolve time conflicts before submitting';
                    isValid = false;
                }
                
                // Existing doctor validation
                if (mode.value === 'existing') {
                    const doctorId = document.getElementById('existingDoctorId');
                    if (!doctorId || !doctorId.value || doctorId.value.trim() === '') {
                        errorMessage = 'Please enter a valid Doctor ID';
                        isValid = false;
                    }
                    
                    // Check if doctor exists
                    const doctorInfoCard = document.getElementById('doctorInfoCard');
                    if (doctorInfoCard && doctorInfoCard.style.display !== 'block') {
                        errorMessage = 'Doctor ID not found. Please check and try again.';
                        isValid = false;
                    }
                }
                
                // New doctor validation
                if (mode.value === 'new') {
                    const nameField = this.querySelector('input[name="name"]');
                    const emailField = this.querySelector('input[name="email"]');
                    
                    if (nameField && !nameField.value.trim()) {
                        errorMessage = 'Please enter doctor name';
                        isValid = false;
                    }
                    
                    if (emailField && emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                        errorMessage = 'Please enter a valid email address';
                        isValid = false;
                    }
                }
                
                if (!isValid) {
                    e.preventDefault();
                    alert(errorMessage);
                    return false;
                }
            });
        }
        
        // ============================================
        // 4. NURSE FORM VALIDATION
        // ============================================
        const nurseForm = document.querySelector('#addNurse form');
        if (nurseForm) {
            nurseForm.addEventListener('submit', function(e) {
                const nameField = this.querySelector('input[name="name"]');
                const emailField = this.querySelector('input[name="email"]');
                const phoneField = this.querySelector('input[name="phone"]');
                const shiftField = this.querySelector('select[name="shift"]');
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter nurse name');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
                
                if (phoneField.value.trim() && !validatePhone(phoneField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid phone number');
                    return false;
                }
                
                if (!shiftField.value) {
                    e.preventDefault();
                    alert('Please select a shift');
                    return false;
                }
            });
        }
        
        // ============================================
        // 5. RECEPTIONIST FORM VALIDATION
        // ============================================
        const receptionistForm = document.querySelector('#addReceptionist form');
        if (receptionistForm) {
            receptionistForm.addEventListener('submit', function(e) {
                const nameField = this.querySelector('input[name="name"]');
                const emailField = this.querySelector('input[name="email"]');
                const phoneField = this.querySelector('input[name="phone"]');
                const shiftField = this.querySelector('select[name="shift"]');
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter receptionist name');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
                
                if (phoneField.value.trim() && !validatePhone(phoneField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid phone number');
                    return false;
                }
                
                if (!shiftField.value) {
                    e.preventDefault();
                    alert('Please select a shift');
                    return false;
                }
            });
        }
        
        // ============================================
        // 6. PHARMACY FORM VALIDATION
        // ============================================
        const pharmacyForm = document.querySelector('#addPharmacy form');
        if (pharmacyForm) {
            pharmacyForm.addEventListener('submit', function(e) {
                const nameField = this.querySelector('input[name="name"]');
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter pharmacy name');
                    return false;
                }
            });
        }
        
        // ============================================
        // 7. PHARMACIST FORM VALIDATION
        // ============================================
        const pharmacistForm = document.querySelector('#addPharmacist form');
        if (pharmacistForm) {
            pharmacistForm.addEventListener('submit', function(e) {
                const pharmacyField = this.querySelector('select[name="pharmacy_id"]');
                const nameField = this.querySelector('input[name="name"]');
                const emailField = this.querySelector('input[name="email"]');
                
                if (!pharmacyField.value) {
                    e.preventDefault();
                    alert('Please select a pharmacy');
                    return false;
                }
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter pharmacist name');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
            });
        }
        
        // ============================================
        // 8. PHARMACY BILLER FORM VALIDATION
        // ============================================
        const billerForm = document.querySelector('#addPharmacyBiller form');
        if (billerForm) {
            billerForm.addEventListener('submit', function(e) {
                const pharmacyField = this.querySelector('select[name="pharmacy_id"]');
                const nameField = this.querySelector('input[name="name"]');
                const emailField = this.querySelector('input[name="email"]');
                
                if (!pharmacyField.value) {
                    e.preventDefault();
                    alert('Please select a pharmacy');
                    return false;
                }
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter biller name');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
            });
        }
        
        // ============================================
        // 9. LAB FORM VALIDATION
        // ============================================
        const labForm = document.querySelector('#addLab form');
        if (labForm) {
            labForm.addEventListener('submit', function(e) {
                const labNameField = this.querySelector('input[name="lab_name"]');
                
                if (!labNameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter lab name');
                    return false;
                }
            });
        }
        
        // ============================================
        // 10. LAB ASSISTANT FORM VALIDATION
        // ============================================
        const labAssistantForm = document.querySelector('#addLabAssistant form');
        if (labAssistantForm) {
            labAssistantForm.addEventListener('submit', function(e) {
                const labField = this.querySelector('select[name="lab_id"]');
                const nameField = this.querySelector('input[name="name"]');
                const emailField = this.querySelector('input[name="email"]');
                
                if (!labField.value) {
                    e.preventDefault();
                    alert('Please select a lab');
                    return false;
                }
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter lab assistant name');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
            });
        }
        
        // ============================================
        // 11. SUPPORT STAFF FORM VALIDATION
        // ============================================
        const supportStaffForm = document.querySelector('#supportStaff form');
        if (supportStaffForm) {
            supportStaffForm.addEventListener('submit', function(e) {
                const nameField = this.querySelector('input[name="name"]');
                const phoneField = this.querySelector('input[name="phone"]');
                const roleField = this.querySelector('select[name="role"]');
                const shiftField = this.querySelector('select[name="shift"]');
                
                if (!nameField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter staff name');
                    return false;
                }
                
                if (!phoneField.value.trim()) {
                    e.preventDefault();
                    alert('Please enter phone number');
                    return false;
                } else if (!validatePhone(phoneField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid phone number');
                    return false;
                }
                
                if (!roleField.value) {
                    e.preventDefault();
                    alert('Please select a role');
                    return false;
                }
                
                if (!shiftField.value) {
                    e.preventDefault();
                    alert('Please select a shift');
                    return false;
                }
            });
        }
        
        // ============================================
        // 12. HOSPITAL PROFILE FORM VALIDATION
        // ============================================
        const profileForm = document.getElementById('hospitalProfileForm');
        if (profileForm) {
            profileForm.addEventListener('submit', function(e) {
                const hospitalName = this.querySelector('input[name="name"]');
                const phoneField = this.querySelector('input[name="phone"]');
                const emailField = this.querySelector('input[name="official_email"]');
                
                if (!hospitalName.value.trim()) {
                    e.preventDefault();
                    alert('Please enter hospital name');
                    return false;
                }
                
                if (phoneField.value.trim() && !validatePhone(phoneField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid phone number');
                    return false;
                }
                
                if (emailField.value.trim() && !validateEmail(emailField.value.trim())) {
                    e.preventDefault();
                    alert('Please enter a valid email address');
                    return false;
                }
            });
        }
        
        // ============================================
        // 13. ROOM MANAGEMENT FORM VALIDATION
        // ============================================
        const roomForm = document.querySelector('#roomManagement form');
        if (roomForm) {
            roomForm.addEventListener('submit', function(e) {
                const roomNumber = this.querySelector('input[name="room_number"]');
                const roomType = this.querySelector('select[name="room_type"]');
                const chargePerDay = this.querySelector('input[name="charge_per_day"]');
                const bedCount = this.querySelector('input[name="bed_count"]');
                
                if (!roomNumber.value.trim()) {
                    e.preventDefault();
                    alert('Please enter room number');
                    return false;
                }
                
                if (!roomType.value) {
                    e.preventDefault();
                    alert('Please select room type');
                    return false;
                }
                
                if (!chargePerDay.value || parseFloat(chargePerDay.value) <= 0) {
                    e.preventDefault();
                    alert('Please enter a valid charge per day');
                    return false;
                }
                
                if (bedCount.value && parseInt(bedCount.value) < 1) {
                    e.preventDefault();
                    alert('Bed count must be at least 1');
                    return false;
                }
                
                // Check for duplicate room number
                const errorMsg = document.getElementById('roomNumberError');
                if (errorMsg && !errorMsg.classList.contains('d-none')) {
                    e.preventDefault();
                    alert('Room number already exists. Please use a different room number.');
                    return false;
                }
            });
        }
        
        // ============================================
        // 14. AUTO-POPULATE HOSPITAL ID
        // ============================================
        function populateHospitalId() {
            const hospitalIdField = document.querySelector('input[name="hospital_id"]');
            if (hospitalIdField && hospitalIdField.value) {
                const hospitalId = hospitalIdField.value;
                const allHospitalIdFields = document.querySelectorAll('input[name="hospital_id"]');
                
                allHospitalIdFields.forEach(field => {
                    if (!field.value) {
                        field.value = hospitalId;
                    }
                });
            }
        }
        
        populateHospitalId();
        
        // ============================================
        // 15. CHARACTER COUNTERS FOR TEXTAREAS
        // ============================================
        function addCharacterCounter(textarea, maxLength) {
            if (!textarea) return;
            
            const counter = document.createElement('div');
            counter.className = 'character-counter text-muted small mt-1';
            counter.innerHTML = `0/${maxLength} characters`;
            textarea.parentNode.appendChild(counter);
            
            textarea.addEventListener('input', function() {
                const length = this.value.length;
                counter.innerHTML = `${length}/${maxLength} characters`;
                
                if (length > maxLength) {
                    counter.classList.add('text-danger');
                    this.value = this.value.substring(0, maxLength);
                    counter.innerHTML = `${maxLength}/${maxLength} characters (max reached)`;
                } else {
                    counter.classList.remove('text-danger');
                }
            });
        }
        
        const textareas = document.querySelectorAll('textarea');
        textareas.forEach(textarea => {
            const maxLength = textarea.getAttribute('maxlength') || 500;
            addCharacterCounter(textarea, maxLength);
        });
        
        // ============================================
        // 16. FORM RESET HANDLERS
        // ============================================
        const resetButtons = document.querySelectorAll('button[type="reset"]');
        resetButtons.forEach(button => {
            button.addEventListener('click', function() {
                const form = this.closest('form');
                if (form) {
                    setTimeout(() => {
                        const invalidFields = form.querySelectorAll('.is-invalid, .is-valid');
                        invalidFields.forEach(field => {
                            field.classList.remove('is-invalid', 'is-valid');
                        });
                        
                        const errorMessages = form.querySelectorAll('.email-error, .phone-error');
                        errorMessages.forEach(error => error.remove());
                    }, 100);
                }
            });
        });
        
        // ============================================
        // 17. UTILITY FUNCTIONS (Global)
        // ============================================
        window.validateDateRange = function(startDateField, endDateField) {
            const startDate = new Date(startDateField.value);
            const endDate = new Date(endDateField.value);
            
            if (startDate && endDate && startDate > endDate) {
                alert('End date must be after start date');
                return false;
            }
            return true;
        };
        
        window.validateTimeRange = function(startTimeField, endTimeField) {
            if (startTimeField.value && endTimeField.value && startTimeField.value >= endTimeField.value) {
                alert('End time must be after start time');
                return false;
            }
            return true;
        };
        
        window.isFieldEmpty = function(field) {
            return !field || !field.value || field.value.trim() === '';
        };
        
        window.highlightEmptyFields = function(form, fieldNames) {
            let isEmpty = false;
            
            fieldNames.forEach(fieldName => {
                const field = form.querySelector(`[name="${fieldName}"]`);
                if (field && window.isFieldEmpty(field)) {
                    field.classList.add('is-invalid');
                    isEmpty = true;
                } else if (field) {
                    field.classList.remove('is-invalid');
                }
            });
            
            return isEmpty;
        };
        
        console.log('Hospital Dashboard Validations Loaded Successfully');
    });
})();
document.addEventListener('DOMContentLoaded', function() {
    // 1. Select all forms on the page
    const forms = document.querySelectorAll('form');

    // 2. Regex Patterns for validation
    const patterns = {
        email: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
        phone: /^[0-9+\-\s()]{10,15}$/, // basic 10-15 digit phone validation
        name: /^[a-zA-Z\s\.\-]{2,50}$/   // at least 2 chars, allows letters, spaces, dots
    };

    // 3. Helper: Show Error Message
    const showError = (input, message) => {
        clearError(input); // Clean up existing messages first

        input.classList.add('is-invalid');
        input.classList.remove('is-valid');

        const errorDiv = document.createElement('div');
        errorDiv.className = 'invalid-feedback';
        errorDiv.innerText = message;

        // If the input is inside an .input-group (like doctor ID), append error after the group
        if (input.parentElement.classList.contains('input-group')) {
            input.parentElement.parentNode.insertBefore(errorDiv, input.parentElement.nextSibling);
        } else {
            input.parentNode.insertBefore(errorDiv, input.nextSibling);
        }
    };

    // 4. Helper: Clear Error Message
    const clearError = (input) => {
        input.classList.remove('is-invalid');
        input.classList.add('is-valid'); // Optional: Highlights green when valid
        
        let nextEl = input.nextElementSibling;
        if (input.parentElement.classList.contains('input-group')) {
            nextEl = input.parentElement.nextElementSibling;
        }

        if (nextEl && nextEl.classList.contains('invalid-feedback')) {
            nextEl.remove();
        }
    };

    // 5. Core Validation Logic per Input
    const validateInput = (input) => {
        // Ignore buttons, hidden fields, or disabled fields
        if (['hidden', 'submit', 'button', 'file'].includes(input.type) || input.disabled) {
            return true;
        }

        // Ignore fields that are currently hidden by CSS (e.g., Doctor Mode toggle)
        if (input.closest('.d-none') || input.offsetParent === null) {
            clearError(input);
            return true;
        }

        const value = input.value.trim();

        // Check if Required
        if (input.hasAttribute('required') && !value) {
            showError(input, 'This field is required.');
            return false;
        }

        // If it's empty but NOT required, it is valid
        if (!value && !input.hasAttribute('required')) {
            clearError(input);
            return true;
        }

        // Type: Email
        if (input.type === 'email' || input.name.toLowerCase().includes('email')) {
            if (!patterns.email.test(value)) {
                showError(input, 'Please enter a valid email address.');
                return false;
            }
        }

        // Type: Phone/Tel
        if (input.type === 'tel' || input.name.toLowerCase().includes('phone')) {
            if (!patterns.phone.test(value)) {
                showError(input, 'Please enter a valid 10-digit phone number.');
                return false;
            }
        }

        // Type: Name (Specific to inputs named "name")
        if (input.name === 'name' && value) {
            if (!patterns.name.test(value)) {
                showError(input, 'Name should contain only letters and spaces (min 2 chars).');
                return false;
            }
        }

        // Type: Number (Check mins)
        if (input.type === 'number') {
            if (input.hasAttribute('min') && Number(value) < Number(input.getAttribute('min'))) {
                showError(input, `Value must be at least ${input.getAttribute('min')}.`);
                return false;
            }
        }

        // If it passed all tests
        clearError(input);
        return true;
    };

    // 6. Attach Event Listeners to all forms
    forms.forEach(form => {
        // Don't attach to search forms like inventorySearchForm if you don't want strict blocks
        if (form.id === 'inventorySearchForm') return; 

        const inputs = form.querySelectorAll('input, select, textarea');
        
        // Real-time validation (Blur & Input changes)
        inputs.forEach(input => {
            // Validate when user leaves the field
            input.addEventListener('blur', () => validateInput(input));

            // Remove error immediately when user starts typing
            input.addEventListener('input', () => {
                if (input.classList.contains('is-invalid')) {
                    validateInput(input);
                }
            });
            
            // For select dropdowns
            input.addEventListener('change', () => validateInput(input));
        });

        // Submit event validation
        form.addEventListener('submit', function(e) {
            let isFormValid = true;

            // Validate all visible inputs in this specific form
            inputs.forEach(input => {
                if (!validateInput(input)) {
                    isFormValid = false;
                }
            });

            // Extra specific logic for your Doctor form conflict warning
            if (form.id === 'doctorForm') {
                const timeWarning = document.getElementById('timeConflictWarning');
                if (timeWarning && window.getComputedStyle(timeWarning).display === 'block') {
                    isFormValid = false;
                    // Do not submit if there's a time conflict
                }
            }

            // Stop submission if form is invalid
            if (!isFormValid) {
                e.preventDefault(); 
                
                // Smooth scroll to the first field that has an error
                const firstInvalid = form.querySelector('.is-invalid');
                if (firstInvalid) {
                    firstInvalid.scrollIntoView({ behavior: 'smooth', block: 'center' });
                    firstInvalid.focus();
                }
            }
        });
    });
});
