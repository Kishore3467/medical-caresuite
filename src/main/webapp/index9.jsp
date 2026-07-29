<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediCare | Premium Health Booking</title>
    <link rel="stylesheet" href="style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>

    <!-- Header -->
    <header>
        <div class="logo">
            <i class="fas fa-heartbeat" style="color: var(--primary)"></i> MediCare
        </div>
        <nav>
            <ul>
                <li><a href="#home">Home</a></li>
                <li><a href="#departments">Departments</a></li>
                <li><a href="#book">Book Now</a></li>
            </ul>
        </nav>
        <a href="#book" class="btn-primary">Emergency</a>
    </header>

    <!-- Hero Section -->
    <section id="home" class="hero">
        <div class="hero-content">
            <h1>Your Health, <br>Our Priority</h1>
            <p>Experience world-class healthcare with our premium medical facilities. Book appointments with top specialists instantly.</p>
            <a href="#book" class="btn-primary">Book Appointment</a>
        </div>
        <div class="hero-visual">
            <div class="blob"></div>
            <div class="hero-card glass">
                <div style="display: flex; align-items: center; gap: 1rem; margin-bottom: 1rem;">
                    <div style="width: 50px; height: 50px; background: var(--white); border-radius: 50%; display: flex; align-items: center; justify-content: center;">
                        <i class="fas fa-user-md" style="font-size: 1.5rem; color: var(--primary)"></i>
                    </div>
                    <div>
                        <h3 style="font-size: 1.1rem;">Dr. Sarah Smith</h3>
                        <p style="font-size: 0.9rem; color: gray;">Cardiologist</p>
                    </div>
                </div>
                <div style="background: rgba(255,255,255,0.5); padding: 0.5rem; border-radius: 8px; margin-bottom: 0.5rem; font-size: 0.9rem;">
                    <i class="far fa-clock" style="color: var(--primary)"></i> 10:00 AM - 11:30 AM
                </div>
                <button class="btn-primary" style="width: 100%; font-size: 0.9rem; padding: 0.5rem;">Available Now</button>
            </div>
        </div>
    </section>

    <!-- Departments -->
    <section id="departments">
        <div class="header-center">
            <h2>Specialized Departments</h2>
            <p>Comprehensive care for all your medical needs</p>
        </div>
        <div class="departments">
            <div class="dept-card glass">
                <i class="fas fa-brain dept-icon"></i>
                <h3>Neurology</h3>
                <p>Advanced care for neurological disorders with state-of-the-art technology.</p>
            </div>
            <div class="dept-card glass">
                <i class="fas fa-baby dept-icon"></i>
                <h3>Pediatrics</h3>
                <p>Compassionate care for infants, children, and adolescents.</p>
            </div>
            <div class="dept-card glass">
                <i class="fas fa-heartbeat dept-icon"></i>
                <h3>Cardiology</h3>
                <p>Heart care ranging from prevention to complex surgery.</p>
            </div>
        </div>
    </section>

    <!-- Booking Section -->
    <section id="book" class="booking-section">
        <div class="header-center">
            <h2>Book an Appointment</h2>
            <p>Fill out the form below to schedule your visit</p>
        </div>

        <div class="form-container glass">
            <!-- In a real JSP, this would point to a servlet e.g. action="BookingServlet" method="post" -->
            <form action="confirm.jsp" method="post" id="bookingForm">
                <div class="form-grid">
                    <div class="form-group">
                        <label for="name">Patient Name</label>
                        <input type="text" id="name" name="name" class="form-control" required placeholder="John Doe">
                    </div>
                    
                    <div class="form-group">
                        <label for="phone">Phone Number</label>
                        <input type="tel" id="phone" name="phone" class="form-control" required placeholder="(555) 123-4567">
                    </div>

                    <div class="form-group">
                        <label for="date">Preferred Date</label>
                        <input type="date" id="date" name="date" class="form-control" required>
                    </div>

                    <div class="form-group">
                        <label for="department">Department</label>
                        <select id="department" name="department" class="form-control">
                            <option value="general">General Medicine</option>
                            <option value="cardiology">Cardiology</option>
                            <option value="neurology">Neurology</option>
                            <option value="pediatrics">Pediatrics</option>
                        </select>
                    </div>

                    <div class="form-group full-width">
                        <label for="message">Symptoms / Notes</label>
                        <textarea id="message" name="message" class="form-control" rows="4" placeholder="Describe your symptoms..."></textarea>
                    </div>

                    <div class="full-width" style="text-align: center;">
                        <button type="submit" class="btn-primary" style="padding: 1rem 3rem; font-size: 1.1rem;">Confirm Booking</button>
                    </div>
                </div>
            </form>
        </div>
    </section>

    <!-- Footer -->
    <footer>
        <p>&copy; <%= new java.util.Date().getYear() + 1900 %> MediCare Hospitals. All rights reserved.</p>
    </footer>

    <script src="script.js"></script>
</body>
</html>
