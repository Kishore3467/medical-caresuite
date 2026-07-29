<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>MediConnect - DB Status Dashboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        body {
            background: #f8fafc;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }
        .card {
            border: none;
            border-radius: 12px;
            box-shadow: 0 4px 10px rgba(0, 0, 0, 0.1);
            transition: all 0.3s ease;
        }
        .card:hover {
            transform: translateY(-3px);
        }
        .icon {
            font-size: 2rem;
            margin-bottom: 10px;
        }
        .count {
            font-size: 1.8rem;
            font-weight: 700;
            color: #1a76d2;
        }
        .card-title {
            font-weight: 500;
            color: #6c757d;
        }
        .header {
            text-align: center;
            margin-bottom: 2rem;
        }
    </style>
</head>
<body>
<div class="container py-5">
    <div class="header">
        <h2 class="text-primary fw-bold"><i class="fas fa-database me-2"></i>MediConnect - Database Dashboard</h2>
        <p class="text-muted">Live stats fetched directly from your Azure MySQL database</p>
    </div>

    <%
        String environment = "azure";  // change to "local" if needed
        String url = "";
        String user = "";
        String pass = "";

        if ("azure".equals(environment)) {
            url = "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                  "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true";
            user = "fmfadmin";
            pass = "@Azure#2025Db!";
        } else {
            url = "jdbc:mysql://localhost:3306/healthcare";
            user = "root";
            pass = "marees2704";
        }

        int hospitalCount = 0, doctorCount = 0, patientCount = 0, appointmentCount = 0;
        String message = "";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection con = DriverManager.getConnection(url, user, pass);

            message = "<div class='alert alert-success'>✅ Connected to <b>" + environment.toUpperCase() + "</b> database successfully!</div>";

            Statement st = con.createStatement();

            ResultSet rs1 = st.executeQuery("SELECT COUNT(*) FROM hospitals");
            if (rs1.next()) hospitalCount = rs1.getInt(1);

            ResultSet rs2 = st.executeQuery("SELECT COUNT(*) FROM doctors");
            if (rs2.next()) doctorCount = rs2.getInt(1);

            ResultSet rs3 = st.executeQuery("SELECT COUNT(*) FROM patients");
            if (rs3.next()) patientCount = rs3.getInt(1);

            ResultSet rs4 = st.executeQuery("SELECT COUNT(*) FROM appointments");
            if (rs4.next()) appointmentCount = rs4.getInt(1);

            con.close();

        } catch (Exception e) {
            message = "<div class='alert alert-danger'>❌ Connection failed: " + e.getMessage() + "</div>";
        }
    %>

    <%= message %>

    <div class="row mt-4">
        <div class="col-md-3 col-sm-6 mb-4">
            <div class="card text-center p-4">
                <div class="icon text-primary"><i class="fas fa-hospital"></i></div>
                <div class="count"><%= hospitalCount %></div>
                <div class="card-title">Hospitals</div>
            </div>
        </div>
        <div class="col-md-3 col-sm-6 mb-4">
            <div class="card text-center p-4">
                <div class="icon text-success"><i class="fas fa-user-md"></i></div>
                <div class="count"><%= doctorCount %></div>
                <div class="card-title">Doctors</div>
            </div>
        </div>
        <div class="col-md-3 col-sm-6 mb-4">
            <div class="card text-center p-4">
                <div class="icon text-warning"><i class="fas fa-user-injured"></i></div>
                <div class="count"><%= patientCount %></div>
                <div class="card-title">Patients</div>
            </div>
        </div>
        <div class="col-md-3 col-sm-6 mb-4">
            <div class="card text-center p-4">
                <div class="icon text-danger"><i class="fas fa-calendar-check"></i></div>
                <div class="count"><%= appointmentCount %></div>
                <div class="card-title">Appointments</div>
            </div>
        </div>
    </div>

    <div class="mt-4 text-center">
        <a href="Bookappointment.jsp" class="btn btn-primary">
            <i class="fas fa-arrow-right me-2"></i>Go to Appointment Page
        </a>
    </div>
</div>
</body>
</html>
