<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%
String doctorName = session.getAttribute("doctorName") != null ? 
                    session.getAttribute("doctorName").toString() : "";
String doctorSpecialty = session.getAttribute("doctorSpecialty") != null ? 
                       session.getAttribute("doctorSpecialty").toString() : "";
%>
<nav class="navbar navbar-expand-lg navbar-custom">
    <div class="container">
        <a class="navbar-brand text-white fw-bold" href="doctor_dashboard.jsp">
            <i class="fas fa-hospital me-2"></i>Healthcare System
        </a>
        <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#doctorNav">
            <span class="navbar-toggler-icon"></span>
        </button>
        <div class="collapse navbar-collapse" id="doctorNav">
            <ul class="navbar-nav me-auto">
                <li class="nav-item">
                    <a class="nav-link text-white" href="doctor_dashboard.jsp">
                        <i class="fas fa-home me-1"></i> Dashboard
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-white" href="doctor_appointments.jsp">
                        <i class="fas fa-calendar-check me-1"></i> Appointments
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-white" href="doctor_patients.jsp">
                        <i class="fas fa-user-injured me-1"></i> Patients
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-white" href="doctor_prescriptions.jsp">
                        <i class="fas fa-prescription me-1"></i> Prescriptions
                    </a>
                </li>
                <li class="nav-item">
                    <a class="nav-link text-white" href="doctor_profile.jsp">
                        <i class="fas fa-user-md me-1"></i> Profile
                    </a>
                </li>
            </ul>
            <div class="navbar-nav ms-auto">
                <span class="navbar-text text-white me-3">
                    <i class="fas fa-user-md me-1"></i> Dr. <%= doctorName %>
                </span>
                <a href="logout.jsp" class="btn logout-btn">
                    <i class="fas fa-sign-out-alt me-1"></i> Logout
                </a>
            </div>
        </div>
    </div>
</nav>