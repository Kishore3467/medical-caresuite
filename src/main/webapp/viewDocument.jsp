<%@ page import="java.sql.*, java.util.*, java.text.*, java.util.Base64" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    int documentId = Integer.parseInt(request.getParameter("document_id"));
    String documentType = request.getParameter("document_type");
    
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        conn = DriverManager.getConnection(
            "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
            "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
            "fmfadmin",
            "@Azure#2025Db!"
        );
        
        if ("image".equals(documentType)) {
            String sql = 
                "SELECT pi.*, pi.image_name AS document_name, " +
                "pt.name AS patient_name, pt.age AS patient_age, pt.gender AS patient_gender, " +
                "d.name AS doctor_name, d.specialization, " +
                "a.appointment_date, a.appointment_time " +
                "FROM prescription_images pi " +
                "JOIN appointments a ON pi.appointment_id = a.id " +
                "JOIN patients pt ON a.patient_id = pt.id " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE pi.id = ?";
            
            ps = conn.prepareStatement(sql);
            ps.setInt(1, documentId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                byte[] imageData = rs.getBytes("image_data");
                String imageName = rs.getString("document_name");
                String base64Image = Base64.getEncoder().encodeToString(imageData);
                
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy 'at' hh:mm a");
                java.util.Date uploadedAt = rs.getTimestamp("uploaded_at");
%>
<div class="row">
    <div class="col-md-12 mb-4">
        <div class="d-flex justify-content-between align-items-center">
            <div>
                <h4 class="mb-0">Medical Image: <%= imageName %></h4>
                <p class="text-muted mb-0">Uploaded: <%= dateFormat.format(uploadedAt) %></p>
            </div>
            <div>
                <span class="badge bg-primary px-3 py-2">
                    <i class="fas fa-image me-1"></i> Medical Image
                </span>
            </div>
        </div>
    </div>
    
    <div class="col-md-4">
        <div class="card mb-4">
            <div class="card-header bg-primary text-white">
                <h6 class="mb-0"><i class="fas fa-user-injured me-2"></i>Patient Information</h6>
            </div>
            <div class="card-body">
                <div class="text-center mb-3">
                    <div class="patient-avatar mx-auto" style="width: 80px; height: 80px; font-size: 2rem; background: linear-gradient(135deg, #1a76d2, #0d47a1);">
                        <%= rs.getString("patient_name").substring(0, 2).toUpperCase() %>
                    </div>
                    <h5 class="mt-3"><%= rs.getString("patient_name") %></h5>
                    <p class="text-muted mb-0">
                        <%= rs.getInt("patient_age") %> years, <%= rs.getString("patient_gender") %>
                    </p>
                </div>
            </div>
        </div>
        
        <div class="card">
            <div class="card-header bg-success text-white">
                <h6 class="mb-0"><i class="fas fa-calendar-check me-2"></i>Appointment Details</h6>
            </div>
            <div class="card-body">
                <div class="mb-3">
                    <h6>Doctor</h6>
                    <p class="mb-1"><strong>Dr. <%= rs.getString("doctor_name") %></strong></p>
                    <p class="text-muted mb-0"><%= rs.getString("specialization") %></p>
                </div>
                
                <div class="mb-3">
                    <h6>Appointment</h6>
                    <p class="mb-1"><strong>Date:</strong> <%= rs.getDate("appointment_date") %></p>
                    <% if (rs.getTime("appointment_time") != null) { %>
                    <p class="mb-0"><strong>Time:</strong> <%= rs.getTime("appointment_time") %></p>
                    <% } %>
                </div>
                
                <div class="mb-3">
                    <h6>Image Information</h6>
                    <p class="mb-1"><strong>File Name:</strong> <%= imageName %></p>
                    <p class="mb-1"><strong>File Size:</strong> <%= String.format("%.1f KB", imageData.length / 1024.0) %></p>
                    <p class="mb-0"><strong>Uploaded:</strong> <%= dateFormat.format(uploadedAt) %></p>
                </div>
            </div>
        </div>
    </div>
    
    <div class="col-md-8">
        <div class="card">
            <div class="card-header bg-info text-white">
                <h6 class="mb-0"><i class="fas fa-image me-2"></i>Image Viewer</h6>
            </div>
            <div class="card-body">
                <div class="image-viewer-container text-center">
                    <img id="imageViewer" src="data:image/jpeg;base64,<%= base64Image %>" 
                         alt="<%= imageName %>" class="img-fluid rounded" 
                         style="max-height: 60vh; cursor: zoom-in;">
                </div>
                <div class="mt-3 text-center">
                    <p class="text-muted mb-0">Click on the image to zoom in/out and navigate</p>
                </div>
            </div>
        </div>
    </div>
</div>
<%
            }
        } else if ("prescription".equals(documentType)) {
            String sql = 
                "SELECT p.*, " +
                "pt.name AS patient_name, pt.age AS patient_age, pt.gender AS patient_gender, " +
                "d.name AS doctor_name, d.specialization, " +
                "a.appointment_date, a.appointment_time " +
                "FROM prescriptions p " +
                "JOIN appointments a ON p.appointment_id = a.id " +
                "JOIN patients pt ON a.patient_id = pt.id " +
                "JOIN doctors d ON a.doctor_id = d.id " +
                "WHERE p.id = ?";
            
            ps = conn.prepareStatement(sql);
            ps.setInt(1, documentId);
            rs = ps.executeQuery();
            
            if (rs.next()) {
                String prescriptionText = rs.getString("prescription");
                SimpleDateFormat dateFormat = new SimpleDateFormat("MMMM dd, yyyy 'at' hh:mm a");
                java.util.Date createdAt = rs.getTimestamp("created_at");
%>
<div class="row">
    <div class="col-md-12 mb-4">
        <div class="d-flex justify-content-between align-items-center">
            <div>
                <h4 class="mb-0">Medical Prescription</h4>
                <p class="text-muted mb-0">Issued: <%= dateFormat.format(createdAt) %></p>
            </div>
            <div>
                <span class="badge bg-success px-3 py-2">
                    <i class="fas fa-prescription me-1"></i> Prescription
                </span>
            </div>
        </div>
    </div>
    
    <div class="col-md-4">
        <div class="card mb-4">
            <div class="card-header bg-primary text-white">
                <h6 class="mb-0"><i class="fas fa-user-injured me-2"></i>Patient Information</h6>
            </div>
            <div class="card-body">
                <div class="text-center mb-3">
                    <div class="patient-avatar mx-auto" style="width: 80px; height: 80px; font-size: 2rem; background: linear-gradient(135deg, #1a76d2, #0d47a1);">
                        <%= rs.getString("patient_name").substring(0, 2).toUpperCase() %>
                    </div>
                    <h5 class="mt-3"><%= rs.getString("patient_name") %></h5>
                    <p class="text-muted mb-0">
                        <%= rs.getInt("patient_age") %> years, <%= rs.getString("patient_gender") %>
                    </p>
                </div>
                
                <div class="vital-signs">
                    <% if (rs.getString("blood_pressure") != null) { %>
                    <div class="vital-item">
                        <div class="vital-label">Blood Pressure</div>
                        <div class="vital-value"><%= rs.getString("blood_pressure") %></div>
                    </div>
                    <% } %>
                    
                    <% if (rs.getString("sugar_level") != null) { %>
                    <div class="vital-item">
                        <div class="vital-label">Sugar Level</div>
                        <div class="vital-value"><%= rs.getString("sugar_level") %></div>
                    </div>
                    <% } %>
                    
                    <% if (rs.getBigDecimal("weight") != null) { %>
                    <div class="vital-item">
                        <div class="vital-label">Weight</div>
                        <div class="vital-value"><%= rs.getBigDecimal("weight") %> kg</div>
                    </div>
                    <% } %>
                    
                    <% if (rs.getBigDecimal("height") != null) { %>
                    <div class="vital-item">
                        <div class="vital-label">Height</div>
                        <div class="vital-value"><%= rs.getBigDecimal("height") %> cm</div>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
        
        <div class="card">
            <div class="card-header bg-success text-white">
                <h6 class="mb-0"><i class="fas fa-calendar-check me-2"></i>Appointment Details</h6>
            </div>
            <div class="card-body">
                <div class="mb-3">
                    <h6>Doctor</h6>
                    <p class="mb-1"><strong>Dr. <%= rs.getString("doctor_name") %></strong></p>
                    <p class="text-muted mb-0"><%= rs.getString("specialization") %></p>
                </div>
                
                <div class="mb-3">
                    <h6>Appointment</h6>
                    <p class="mb-1"><strong>Date:</strong> <%= rs.getDate("appointment_date") %></p>
                    <% if (rs.getTime("appointment_time") != null) { %>
                    <p class="mb-0"><strong>Time:</strong> <%= rs.getTime("appointment_time") %></p>
                    <% } %>
                </div>
                
                <div class="mb-3">
                    <h6>Prescription Information</h6>
                    <p class="mb-1"><strong>ID:</strong> #PR<%= String.format("%04d", rs.getInt("id")) %></p>
                    <p class="mb-0"><strong>Created:</strong> <%= dateFormat.format(createdAt) %></p>
                </div>
            </div>
        </div>
    </div>
    
    <div class="col-md-8">
        <div class="card">
            <div class="card-header bg-warning text-dark">
                <h6 class="mb-0"><i class="fas fa-file-medical me-2"></i>Prescription Content</h6>
            </div>
            <div class="card-body">
                <div class="prescription-content" style="min-height: 300px; max-height: 500px; overflow-y: auto;">
                    <pre style="white-space: pre-wrap; font-family: 'Courier New', monospace; font-size: 1rem; line-height: 1.6; margin: 0;"><%= prescriptionText %></pre>
                </div>
            </div>
        </div>
        
        <% if (rs.getString("blood_pressure") != null || rs.getString("sugar_level") != null) { %>
        <div class="card mt-4">
            <div class="card-header bg-info text-white">
                <h6 class="mb-0"><i class="fas fa-heartbeat me-2"></i>Medical Measurements</h6>
            </div>
            <div class="card-body">
                <div class="row">
                    <% if (rs.getString("blood_pressure") != null) { %>
                    <div class="col-md-6">
                        <div class="text-center p-3" style="background: #ffebee; border-radius: 8px;">
                            <h6>Blood Pressure</h6>
                            <div style="font-size: 1.5rem; font-weight: 600; color: #d32f2f;">
                                <%= rs.getString("blood_pressure") %>
                            </div>
                            <small class="text-muted">mmHg</small>
                        </div>
                    </div>
                    <% } %>
                    
                    <% if (rs.getString("sugar_level") != null) { %>
                    <div class="col-md-6">
                        <div class="text-center p-3" style="background: #e0f2f1; border-radius: 8px;">
                            <h6>Blood Sugar</h6>
                            <div style="font-size: 1.5rem; font-weight: 600; color: #00796b;">
                                <%= rs.getString("sugar_level") %>
                            </div>
                            <small class="text-muted">mg/dL</small>
                        </div>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>
        <% } %>
    </div>
</div>
<%
            }
        }
        
    } catch (Exception e) {
        e.printStackTrace();
%>
<div class="alert alert-danger">
    <i class="fas fa-exclamation-triangle me-2"></i>
    Error loading document: <%= e.getMessage() %>
</div>
<%
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception ignored) {}
        if (ps != null) try { ps.close(); } catch (Exception ignored) {}
        if (conn != null) try { conn.close(); } catch (Exception ignored) {}
    }
%>