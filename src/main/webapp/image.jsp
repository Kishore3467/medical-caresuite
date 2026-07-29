<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
Object uidObj = session.getAttribute("user_id");
String patientId = (uidObj != null) ? String.valueOf(uidObj) : null;
String appointmentId = request.getParameter("appointmentId");
String labRequestId = request.getParameter("labRequestId");
String uploadStatus = request.getParameter("status");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Medical Reports - E-Document Upload</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/viewerjs/1.11.6/viewer.min.css">
    <style>
        :root {
            --primary: #198754;
            --primary-dark: #0d6e47;
            --primary-light: #d1fae5;
            --secondary: #0d6efd;
            --light-bg: #f8f9fa;
            --white: #ffffff;
            --dark: #1f2937;
            --gray: #6b7280;
            --light-gray: #e5e7eb;
        }

        body {
            background: linear-gradient(135deg, var(--primary) 0%, var(--primary-dark) 100%);
            min-height: 100vh;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        .main-container {
            max-width: 1200px;
            margin: 0 auto;
        }

        .header-card {
            background: var(--white);
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(0,0,0,0.08);
            padding: 1.5rem;
            margin-bottom: 1.5rem;
        }

        .upload-card {
            background: var(--white);
            border-radius: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.1);
            overflow: hidden;
        }

        .info-box {
            background: var(--primary-light);
            border-radius: 10px;
            padding: 1.5rem;
            margin-bottom: 1.5rem;
            border-left: 4px solid var(--primary);
        }

        .info-box h5 {
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .upload-area {
            border: 3px dashed var(--light-gray);
            border-radius: 12px;
            padding: 3rem 2rem;
            text-align: center;
            background: var(--light-bg);
            cursor: pointer;
            transition: all 0.3s ease;
        }

        .upload-area:hover, .upload-area.dragover {
            border-color: var(--secondary);
            background: #f0f8ff;
            transform: translateY(-2px);
        }

        .upload-icon {
            font-size: 3.5rem;
            color: var(--primary);
            margin-bottom: 1rem;
        }

        .preview-container {
            display: none;
            margin-top: 25px;
            background: var(--light-bg);
            border-radius: 12px;
            padding: 1.5rem;
        }

        .preview-img {
            max-width: 100%;
            max-height: 400px;
            border-radius: 8px;
            object-fit: contain;
            background: var(--white);
            padding: 15px;
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .thumbnail-grid {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));
            gap: 12px;
            margin-top: 20px;
        }

        .thumbnail {
            width: 100px;
            height: 100px;
            object-fit: cover;
            border-radius: 8px;
            border: 3px solid var(--light-gray);
            cursor: pointer;
            transition: all 0.3s ease;
            position: relative;
        }

        .thumbnail:hover {
            transform: scale(1.05);
            border-color: var(--secondary);
            box-shadow: 0 5px 15px rgba(13, 110, 253, 0.2);
        }

        .thumbnail.active {
            border-color: var(--secondary);
            box-shadow: 0 0 0 3px rgba(13, 110, 253, 0.25);
        }

        .thumbnail .file-type-icon {
            position: absolute;
            bottom: 5px;
            right: 5px;
            background: rgba(255, 255, 255, 0.9);
            border-radius: 50%;
            width: 24px;
            height: 24px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            color: var(--dark);
        }

        .file-card {
            background: var(--white);
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 0.75rem;
            border: 1px solid var(--light-gray);
            transition: all 0.3s ease;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }

        .file-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            border-color: var(--primary-light);
        }

        .file-info {
            font-size: 0.85rem;
            color: var(--gray);
        }

        .report-item {
            background: var(--white);
            border-radius: 10px;
            padding: 1.25rem;
            margin-bottom: 0.75rem;
            border: 1px solid var(--light-gray);
            transition: all 0.3s ease;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }

        .report-item:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.1);
        }

        .report-item.selected {
            background: #e8f4ff;
            border-color: var(--secondary);
            box-shadow: 0 0 0 3px rgba(13, 110, 253, 0.1);
        }

        .status-badge {
            font-size: 0.75rem;
            padding: 4px 10px;
            border-radius: 20px;
            font-weight: 500;
        }

        .modal-img {
            max-width: 100%;
            max-height: 85vh;
            object-fit: contain;
            border-radius: 8px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.2);
        }

        .progress-container {
            background: var(--light-gray);
            border-radius: 20px;
            height: 8px;
            margin: 1.5rem 0;
            overflow: hidden;
            display: none;
        }

        .progress-bar {
            height: 100%;
            background: linear-gradient(90deg, var(--secondary), var(--primary));
            width: 0%;
            transition: width 0.4s ease;
            border-radius: 20px;
        }

        .success-screen {
            text-align: center;
            padding: 3rem 2rem;
            display: none;
            background: var(--white);
            border-radius: 15px;
        }

        .checkmark-circle {
            width: 100px;
            height: 100px;
            background: var(--primary);
            border-radius: 50%;
            margin: 0 auto 2rem;
            display: flex;
            align-items: center;
            justify-content: center;
            animation: scaleIn 0.6s ease-out;
        }

        .checkmark {
            color: var(--white);
            font-size: 3rem;
            animation: bounceIn 0.7s ease-out;
        }

        @keyframes scaleIn {
            from { transform: scale(0); opacity: 0; }
            to { transform: scale(1); opacity: 1; }
        }

        @keyframes bounceIn {
            0% { transform: scale(0.3); opacity: 0; }
            50% { transform: scale(1.1); }
            70% { transform: scale(0.9); }
            100% { transform: scale(1); opacity: 1; }
        }

        .nav-tabs {
            border-bottom: 2px solid var(--light-gray);
        }

        .nav-tabs .nav-link {
            color: var(--gray);
            border: none;
            padding: 12px 24px;
            font-weight: 500;
            border-radius: 8px 8px 0 0;
        }

        .nav-tabs .nav-link:hover {
            color: var(--dark);
            background: var(--light-bg);
        }

        .nav-tabs .nav-link.active {
            color: var(--primary);
            background: var(--white);
            border-bottom: 3px solid var(--primary);
        }

        .selected-count {
            background: var(--primary);
            color: var(--white);
            padding: 2px 10px;
            border-radius: 20px;
            font-size: 0.85rem;
            font-weight: 500;
            margin-left: 8px;
        }

        .batch-actions {
            background: var(--light-bg);
            padding: 1rem;
            border-radius: 10px;
            margin-bottom: 1.5rem;
            border: 2px solid var(--primary-light);
            display: none;
        }

        .action-btn {
            padding: 10px 24px;
            font-weight: 500;
            border-radius: 8px;
            transition: all 0.3s ease;
        }

        .action-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        .preview-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.9);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }

        .preview-overlay img {
            max-width: 95%;
            max-height: 95%;
            object-fit: contain;
            border-radius: 8px;
        }

        .preview-overlay .close-btn {
            position: absolute;
            top: 20px;
            right: 20px;
            background: rgba(255, 255, 255, 0.2);
            border: none;
            color: white;
            width: 50px;
            height: 50px;
            border-radius: 50%;
            font-size: 24px;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            transition: all 0.3s ease;
        }

        .preview-overlay .close-btn:hover {
            background: rgba(255, 255, 255, 0.3);
            transform: rotate(90deg);
        }

        .file-type-badge {
            font-size: 0.7rem;
            padding: 3px 8px;
            border-radius: 12px;
            background: var(--light-bg);
            color: var(--gray);
            margin-left: 8px;
        }

        .btn-icon {
            width: 40px;
            height: 40px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 50%;
            transition: all 0.3s ease;
        }

        .btn-icon:hover {
            transform: scale(1.1);
        }

        .card-title-icon {
            width: 48px;
            height: 48px;
            background: var(--primary-light);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: var(--primary);
            font-size: 1.5rem;
            margin-right: 15px;
        }

        .document-stats {
            background: var(--light-bg);
            border-radius: 10px;
            padding: 1rem;
            margin-bottom: 1.5rem;
        }

        .stat-item {
            text-align: center;
            padding: 1rem;
        }

        .stat-number {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary);
            margin-bottom: 0.5rem;
        }

        .stat-label {
            font-size: 0.9rem;
            color: var(--gray);
        }

        .empty-state {
            text-align: center;
            padding: 4rem 2rem;
            color: var(--gray);
        }

        .empty-state-icon {
            font-size: 4rem;
            color: var(--light-gray);
            margin-bottom: 1.5rem;
            opacity: 0.5;
        }

        @media (max-width: 768px) {
            .thumbnail-grid {
                grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
            }
            
            .thumbnail {
                width: 80px;
                height: 80px;
            }
            
            .nav-tabs .nav-link {
                padding: 10px 15px;
                font-size: 0.9rem;
            }
            
            .upload-area {
                padding: 2rem 1rem;
            }
            
            .upload-icon {
                font-size: 2.5rem;
            }
        }
    </style>
</head>
<body>

<div class="main-container py-4">
    <!-- Header Section -->
    <div class="header-card">
        <div class="d-flex align-items-center mb-3">
            <div class="card-title-icon">
                <i class="fas fa-file-medical"></i>
            </div>
            <div>
                <h1 class="h3 mb-1 text-primary">Medical E-Document Upload</h1>
                <p class="text-muted mb-0">Attach previous medical documents for this visit</p>
            </div>
        </div>
        
        <!-- Info Box -->
        <div class="info-box">
            <h5><i class="fas fa-info-circle me-2"></i>Why Upload Previous Reports?</h5>
            <p class="mb-2">Uploading your previous medical documents helps our lab technicians to:</p>
            <ul class="mb-0 ps-3">
                <li>Compare with current test results for better analysis</li>
                <li>Understand your medical history for accurate diagnosis</li>
                <li>Track progress over time for ongoing treatments</li>
                <li>Reduce duplicate testing and save time</li>
            </ul>
        </div>

        <!-- Document Stats -->
        <div class="document-stats">
            <div class="row text-center">
                <div class="col-md-4 stat-item">
                    <div class="stat-number" id="totalReportsCount">0</div>
                    <div class="stat-label">Total Reports</div>
                </div>
                <div class="col-md-4 stat-item">
                    <div class="stat-number" id="selectedCount">0</div>
                    <div class="stat-label">Selected</div>
                </div>
                <div class="col-md-4 stat-item">
                    <div class="stat-number" id="uploadedToday">0</div>
                    <div class="stat-label">Uploaded Today</div>
                </div>
            </div>
        </div>
    </div>

    <!-- Main Content -->
    <div class="upload-card">
        <!-- Tabs -->
        <ul class="nav nav-tabs px-3 pt-3" id="myTab" role="tablist">
            <li class="nav-item" role="presentation">
                <button class="nav-link active" id="upload-tab" data-bs-toggle="tab" 
                        data-bs-target="#upload" type="button" role="tab">
                    <i class="fas fa-cloud-upload-alt me-2"></i>Upload New Reports
                </button>
            </li>
            <li class="nav-item" role="presentation">
                <button class="nav-link" id="existing-tab" data-bs-toggle="tab" 
                        data-bs-target="#existing" type="button" role="tab">
                    <i class="fas fa-folder-open me-2"></i>Select From Existing
                    <span id="selectedReportsCount" class="selected-count" style="display: none;">0</span>
                </button>
            </li>
        </ul>

        <div class="tab-content p-4" id="myTabContent">
            
            <!-- Upload Tab -->
            <div class="tab-pane fade show active" id="upload" role="tabpanel">
                <div class="text-center mb-4">
                    <i class="fas fa-file-upload upload-icon"></i>
                    <h3 class="text-primary">Upload New Medical Documents</h3>
                    <p class="text-muted">Scan or upload your previous lab reports, prescriptions, and medical records</p>
                </div>

                <% if ("success".equals(uploadStatus)) { %>
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        <i class="fas fa-check-circle me-2"></i>
                        <strong>Success!</strong> Reports uploaded successfully.
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                <% } %>

                <form action="UploadImageServlet" method="post" enctype="multipart/form-data" id="uploadForm">
                    <input type="hidden" name="appointmentId" value="<%= appointmentId %>">

                    <!-- Upload Area -->
                    <div class="upload-area mb-4" onclick="document.getElementById('reportFiles').click()" 
                         id="dropZone">
                        <i class="fas fa-cloud-upload-alt fa-4x text-primary mb-3"></i>
                        <h4 class="text-primary mb-2">Click or Drag & Drop Files</h4>
                        <p class="text-muted mb-3">Upload your previous medical documents in any format</p>
                        <div class="mb-3">
                            <span class="badge bg-primary me-2">JPG/PNG</span>
                            <span class="badge bg-primary me-2">PDF</span>
                            <span class="badge bg-primary me-2">DOC/DOCX</span>
                            <span class="badge bg-primary">TXT</span>
                        </div>
                        <p class="text-muted small">Maximum file size: 10MB per file</p>
                        <input type="file" id="reportFiles" name="reportFiles" 
                               accept="image/*,.pdf,.doc,.docx,.txt" 
                               style="display: none;" 
                               multiple
                               onchange="handleFiles(this)">
                    </div>

                    <!-- Progress Bar -->
                    <div class="progress-container" id="progressContainer">
                        <div class="progress-bar" id="progressBar"></div>
                    </div>

                    <!-- Selected Files Preview -->
                    <div id="selectedFiles" class="mb-4"></div>

                    <!-- Main Preview Section -->
                    <div id="mainPreview" class="preview-container">
                        <div class="d-flex justify-content-between align-items-center mb-3">
                            <h5 class="mb-0">Document Preview</h5>
                            <button type="button" class="btn btn-sm btn-outline-secondary" 
                                    onclick="openFullPreview()">
                                <i class="fas fa-expand me-1"></i>Full Screen
                            </button>
                        </div>
                        
                        <!-- Image Preview -->
                        <div class="text-center mb-3">
                            <img id="imagePreview" class="preview-img" alt="Document Preview">
                        </div>
                        
                        <!-- PDF Preview -->
                        <div id="pdfPreview" class="text-center" style="display: none;">
                            <div class="alert alert-info border-0">
                                <i class="fas fa-file-pdf fa-3x text-danger mb-3"></i>
                                <h5 class="text-danger">PDF Document</h5>
                                <p class="mb-2">PDF preview is not available in browser</p>
                                <p class="small text-muted" id="pdfFileName"></p>
                                <button type="button" class="btn btn-danger mt-2" 
                                        onclick="downloadCurrentFile()">
                                    <i class="fas fa-download me-2"></i>Download PDF
                                </button>
                            </div>
                        </div>
                        
                        <!-- Document Preview -->
                        <div id="docPreview" class="text-center" style="display: none;">
                            <div class="alert alert-warning border-0">
                                <i class="fas fa-file-word fa-3x text-primary mb-3"></i>
                                <h5 class="text-primary">Word Document</h5>
                                <p class="mb-2">Document preview is not available in browser</p>
                                <p class="small text-muted" id="docFileName"></p>
                                <button type="button" class="btn btn-primary mt-2" 
                                        onclick="downloadCurrentFile()">
                                    <i class="fas fa-download me-2"></i>Download Document
                                </button>
                            </div>
                        </div>
                        
                        <!-- Thumbnail Grid -->
                        <div id="thumbnails" class="thumbnail-grid"></div>
                    </div>

                    <!-- Instructions -->
                    <div class="mb-4">
                        <label for="instructions" class="form-label">
                            <i class="fas fa-sticky-note me-2 text-primary"></i>
                            Special Instructions (Optional)
                        </label>
                        <textarea class="form-control" id="instructions" name="instructions" 
                                  rows="3" placeholder="Add any notes or instructions for the lab technician..."></textarea>
                    </div>

                    <button type="submit" class="btn btn-success btn-lg w-100 py-3 action-btn" 
                            id="submitBtn" disabled>
                        <i class="fas fa-upload me-2"></i>Upload Documents to Medical Record
                    </button>
                </form>
            </div>

            <!-- Existing Reports Tab -->
            <div class="tab-pane fade" id="existing" role="tabpanel">
                <div class="text-center mb-4">
                    <i class="fas fa-folder-open fa-3x text-primary mb-3"></i>
                    <h3 class="text-primary">Select From Existing Documents</h3>
                    <p class="text-muted">Choose from your previously uploaded medical reports</p>
                </div>
                
                <!-- Batch Actions -->
                <div class="batch-actions" id="batchActions">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <h6 class="mb-0" id="selectedCountText">No documents selected</h6>
                        </div>
                        <div>
                            <button type="button" class="btn btn-outline-danger btn-sm me-2" 
                                    onclick="clearAllSelections()">
                                <i class="fas fa-times me-1"></i>Clear All
                            </button>
                            <button type="button" class="btn btn-outline-primary btn-sm" 
                                    onclick="selectAllReports()">
                                <i class="fas fa-check-double me-1"></i>Select All
                            </button>
                        </div>
                    </div>
                </div>
                
                <!-- Existing Reports Form -->
                <form action="SubmitSelectedReportsServlet" method="post" id="existingReportsForm">
                    <input type="hidden" name="appointmentId" value="<%= appointmentId != null ? appointmentId : "" %>">
                    <input type="hidden" name="patientId" value="<%= patientId != null ? patientId : "" %>">
                    
                    <div id="existingReports">
                        <div class="text-center py-5">
                            <div class="spinner-border text-primary" role="status">
                                <span class="visually-hidden">Loading...</span>
                            </div>
                            <p class="mt-3 text-muted">Loading your medical documents...</p>
                        </div>
                    </div>
                    
                    <!-- No Reports Message -->
                    <div id="noReports" class="empty-state" style="display: none;">
                        <i class="fas fa-file-alt empty-state-icon"></i>
                        <h5 class="text-muted mb-3">No Medical Documents Found</h5>
                        <p class="text-muted mb-4">You haven't uploaded any medical documents yet.</p>
                        <button class="btn btn-primary btn-lg" onclick="switchToUploadTab()">
                            <i class="fas fa-upload me-2"></i>Upload Your First Document
                        </button>
                    </div>
                    
                    <!-- Submit Button -->
                    <div class="text-center mt-4">
                        <button type="button" class="btn btn-primary btn-lg action-btn" 
                                id="submitExistingBtn" style="display: none;" 
                                onclick="submitSelectedReports()">
                            <i class="fas fa-paper-plane me-2"></i>
                            Attach Selected Documents to This Visit
                        </button>
                    </div>
                </form>
            </div>
        </div>

        <!-- Success Screen -->
        <div class="success-screen" id="successScreen">
            <div class="checkmark-circle">
                <i class="fas fa-check checkmark"></i>
            </div>
            <h3 class="text-success mb-3">Documents Successfully Attached!</h3>
            <p class="text-muted mb-4">Your medical documents have been added to your medical record.</p>
            
            <div class="alert alert-success border-0">
                <div class="row">
                    <div class="col-md-6 mb-3">
                        <div class="d-flex align-items-center">
                            <i class="fas fa-file-medical fa-2x me-3 text-success"></i>
                            <div>
                                <div class="small text-muted">Lab Request</div>
                                <div class="h6 mb-0">#<%= labRequestId != null ? labRequestId : "N/A" %></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 mb-3">
                        <div class="d-flex align-items-center">
                            <i class="fas fa-user fa-2x me-3 text-success"></i>
                            <div>
                                <div class="small text-muted">Patient ID</div>
                                <div class="h6 mb-0">#<%= patientId != null ? patientId : "N/A" %></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="mt-4">
                <button class="btn btn-outline-primary btn-lg me-3" onclick="window.location.href='PatientDashboard.jsp'">
                    <i class="fas fa-home me-2"></i>Return to Dashboard
                </button>
                <button class="btn btn-primary btn-lg" onclick="uploadAnother()">
                    <i class="fas fa-plus me-2"></i>Upload More Documents
                </button>
            </div>
        </div>
    </div>
</div>

<!-- Full Screen Preview Overlay -->
<div class="preview-overlay" id="fullPreviewOverlay">
    <button class="close-btn" onclick="closeFullPreview()">
        <i class="fas fa-times"></i>
    </button>
    <img id="fullPreviewImage" src="" alt="Full Preview">
</div>

<!-- Preview Modal (for file info) -->
<div class="modal fade" id="previewModal" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title">
                    <i class="fas fa-file-medical me-2"></i>
                    Document Preview
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body text-center">
                <img id="modalImage" class="modal-img" alt="Full Preview">
                <div id="modalPdf" style="display: none;">
                    <div class="alert alert-info border-0">
                        <i class="fas fa-file-pdf fa-4x text-danger mb-3"></i>
                        <h5 class="text-danger">PDF Document</h5>
                        <p class="mb-3">This document is in PDF format</p>
                        <a href="#" id="pdfDownloadLink" class="btn btn-danger btn-lg">
                            <i class="fas fa-download me-2"></i>Download PDF
                        </a>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Close</button>
                <a href="#" id="downloadLink" class="btn btn-primary" download>
                    <i class="fas fa-download me-2"></i>Download
                </a>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/viewerjs/1.11.6/viewer.min.js"></script>
<script>
    // Global variables
    let selectedFiles = [];
    let currentPreviewIndex = 0;
    let selectedReportIds = new Set();
    let existingReports = [];

    // Initialize drop zone
    const dropZone = document.getElementById('dropZone');
    const fileInput = document.getElementById('reportFiles');

    if (dropZone && fileInput) {
        // Click to select files
        dropZone.addEventListener('click', () => fileInput.click());

        // Drag and drop functionality
        ['dragover', 'dragenter'].forEach(event => {
            dropZone.addEventListener(event, (e) => {
                e.preventDefault();
                dropZone.classList.add('dragover');
            });
        });

        ['dragleave', 'dragend', 'drop'].forEach(event => {
            dropZone.addEventListener(event, (e) => {
                e.preventDefault();
                dropZone.classList.remove('dragover');
            });
        });

        dropZone.addEventListener('drop', (e) => {
            e.preventDefault();
            const files = e.dataTransfer.files;
            handleFiles({ files: files });
        });
    }

    // Handle file selection
    function handleFiles(input) {
        const files = input.files;
        
        // Validate files
        const validFiles = Array.from(files).filter(file => {
            if (file.size > 10 * 1024 * 1024) {
                alert(`File "${file.name}" exceeds 10MB limit and will be skipped.`);
                return false;
            }
            return true;
        });
        
        selectedFiles = [...selectedFiles, ...validFiles];
        
        if (selectedFiles.length > 0) {
            displaySelectedFiles();
            displayMainPreview(0);
            document.getElementById('submitBtn').disabled = false;
            
            // Update file input
            const dataTransfer = new DataTransfer();
            selectedFiles.forEach(file => dataTransfer.items.add(file));
            fileInput.files = dataTransfer.files;
        }
    }

    // Display selected files
    function displaySelectedFiles() {
        const container = document.getElementById('selectedFiles');
        const mainPreview = document.getElementById('mainPreview');
        
        container.innerHTML = '';
        if (mainPreview) {
            mainPreview.style.display = 'block';
        }
        
        selectedFiles.forEach((file, index) => {
            const fileType = getFileType(file);
            const fileCard = document.createElement('div');
            fileCard.className = 'file-card';
            fileCard.innerHTML =
                '<div class="d-flex justify-content-between align-items-center">' +
                    '<div class="d-flex align-items-center">' +
                        '<div class="me-3">' +
                            '<i class="fas ' + getFileIcon(file) + ' fa-2x text-primary"></i>' +
                        '</div>' +
                        '<div>' +
                            '<div class="d-flex align-items-center mb-1">' +
                                '<strong class="me-2">' + file.name + '</strong>' +
                                '<span class="file-type-badge">' + fileType.toUpperCase() + '</span>' +
                            '</div>' +
                            '<div class="file-info">' +
                                '<i class="far fa-calendar me-1"></i>' +
                                new Date(file.lastModified).toLocaleDateString() +
                                '<i class="fas fa-weight ms-3 me-1"></i>' +
                                formatFileSize(file.size) +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                    '<div class="d-flex gap-2">' +
                        '<button type="button" class="btn btn-sm btn-outline-primary btn-icon" onclick="previewFile(' + index + ')">' +
                            '<i class="fas fa-eye"></i>' +
                        '</button>' +
                        '<button type="button" class="btn btn-sm btn-outline-danger btn-icon" onclick="removeFile(' + index + ')">' +
                            '<i class="fas fa-times"></i>' +
                        '</button>' +
                    '</div>' +
                '</div>';

            container.appendChild(fileCard);
        });

        generateThumbnails();
        updateStats();
    }

    // Generate thumbnails
    function generateThumbnails() {
        const thumbnailsContainer = document.getElementById('thumbnails');
        if (!thumbnailsContainer) return;
        
        thumbnailsContainer.innerHTML = '';
        
        selectedFiles.forEach((file, index) => {
            if (file.type.startsWith('image/')) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const thumbnail = document.createElement('img');
                    thumbnail.className = 'thumbnail';
                    if (index === currentPreviewIndex) {
                        thumbnail.classList.add('active');
                    }

                    thumbnail.src = e.target.result;
                    thumbnail.alt = file.name;
                    thumbnail.onclick = () => displayMainPreview(index);
                    
                    const iconDiv = document.createElement('div');
                    iconDiv.className = 'file-type-icon';
                    iconDiv.innerHTML = '<i class="fas fa-image"></i>';
                    thumbnail.appendChild(iconDiv);
                    
                    thumbnailsContainer.appendChild(thumbnail);
                };
                reader.readAsDataURL(file);
            } else {
                const thumbnail = document.createElement('div');
                thumbnail.className = 'thumbnail';
                if (index === currentPreviewIndex) {
                    thumbnail.classList.add('active');
                }

                thumbnail.style.cssText = 'background: #f8f9fa; color: #495057; cursor: pointer;';
                thumbnail.onclick = () => displayMainPreview(index);
                
                const icon = document.createElement('i');
                icon.className = getFileIcon(file) + ' fa-2x';
                thumbnail.appendChild(icon);
                
                thumbnailsContainer.appendChild(thumbnail);
            }
        });
    }

    // Display main preview
    function displayMainPreview(index) {
        currentPreviewIndex = index;
        const file = selectedFiles[index];
        
        // Reset all previews
        ['imagePreview', 'pdfPreview', 'docPreview'].forEach(id => {
            const elem = document.getElementById(id);
            if (elem) elem.style.display = 'none';
        });
        
        // Update active thumbnail
        document.querySelectorAll('.thumbnail').forEach((thumb, i) => {
            thumb.classList.toggle('active', i === index);
        });
        
        if (file.type.startsWith('image/')) {
            const reader = new FileReader();
            reader.onload = function(e) {
                const imagePreview = document.getElementById('imagePreview');
                if (imagePreview) {
                    imagePreview.src = e.target.result;
                    imagePreview.style.display = 'block';
                }
            };
            reader.readAsDataURL(file);
        } else if (file.type.includes('pdf')) {
            const pdfPreview = document.getElementById('pdfPreview');
            const pdfFileName = document.getElementById('pdfFileName');
            if (pdfPreview && pdfFileName) {
                pdfPreview.style.display = 'block';
                pdfFileName.textContent = file.name;
            }
        } else {
            const docPreview = document.getElementById('docPreview');
            const docFileName = document.getElementById('docFileName');
            if (docPreview && docFileName) {
                docPreview.style.display = 'block';
                docFileName.textContent = file.name;
            }
        }
    }

    // Preview file in modal
    function previewFile(index) {
        const file = selectedFiles[index];
        
        if (file.type.startsWith('image/')) {
            const reader = new FileReader();
            reader.onload = function(e) {
                const modalImage = document.getElementById('modalImage');
                const modalPdf = document.getElementById('modalPdf');
                const downloadLink = document.getElementById('downloadLink');
                
                if (modalImage && modalPdf && downloadLink) {
                    modalImage.src = e.target.result;
                    modalImage.style.display = 'block';
                    modalPdf.style.display = 'none';
                    downloadLink.href = e.target.result;
                    downloadLink.download = file.name;
                    
                    const modal = new bootstrap.Modal(document.getElementById('previewModal'));
                    modal.show();
                }
            };
            reader.readAsDataURL(file);
        }
    }

    // Open full screen preview
    function openFullPreview() {
        const file = selectedFiles[currentPreviewIndex];
        if (file && file.type.startsWith('image/')) {
            const reader = new FileReader();
            reader.onload = function(e) {
                const overlay = document.getElementById('fullPreviewOverlay');
                const image = document.getElementById('fullPreviewImage');
                if (overlay && image) {
                    image.src = e.target.result;
                    overlay.style.display = 'flex';
                }
            };
            reader.readAsDataURL(file);
        } else {
            alert('Full screen preview is only available for images.');
        }
    }

    function closeFullPreview() {
        const overlay = document.getElementById('fullPreviewOverlay');
        if (overlay) {
            overlay.style.display = 'none';
        }
    }

    // Download current file
    function downloadCurrentFile() {
        const file = selectedFiles[currentPreviewIndex];
        if (file) {
            const url = URL.createObjectURL(file);
            const a = document.createElement('a');
            a.href = url;
            a.download = file.name;
            document.body.appendChild(a);
            a.click();
            document.body.removeChild(a);
            URL.revokeObjectURL(url);
        }
    }

    // Remove file
    function removeFile(index) {
        selectedFiles.splice(index, 1);
        
        // Update file input
        const dataTransfer = new DataTransfer();
        selectedFiles.forEach(file => dataTransfer.items.add(file));
        fileInput.files = dataTransfer.files;
        
        if (selectedFiles.length === 0) {
            document.getElementById('mainPreview').style.display = 'none';
            document.getElementById('selectedFiles').innerHTML = '';
            document.getElementById('submitBtn').disabled = true;
        } else {
            displaySelectedFiles();
            displayMainPreview(Math.min(index, selectedFiles.length - 1));
        }
        
        updateStats();
    }

    // File helper functions
    function getFileType(file) {
        if (file.type.startsWith('image/')) return 'image';
        if (file.type.includes('pdf')) return 'pdf';
        if (file.type.includes('word') || file.type.includes('document')) return 'word';
        return 'file';
    }

    function getFileIcon(file) {
        if (file.type.startsWith('image/')) return 'fa-image';
        if (file.type.includes('pdf')) return 'fa-file-pdf';
        if (file.type.includes('word') || file.type.includes('document')) return 'fa-file-word';
        return 'fa-file';
    }

    function formatFileSize(bytes) {
        if (bytes === 0) return '0 Bytes';
        const k = 1024;
        const sizes = ['Bytes', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    // Update statistics
    function updateStats() {
        const totalCount = document.getElementById('totalReportsCount');
        const selectedCount = document.getElementById('selectedCount');
        const uploadedToday = document.getElementById('uploadedToday');
        
        if (totalCount) totalCount.textContent = selectedFiles.length;
        if (selectedCount) selectedCount.textContent = selectedFiles.length;
        if (uploadedToday) uploadedToday.textContent = '0'; // You can implement this logic
    }

    // Existing Reports Functions
    function toggleReportSelection(reportId, element) {
        const reportItem = element.closest('.report-item');
        
        if (selectedReportIds.has(reportId)) {
            selectedReportIds.delete(reportId);
            reportItem.classList.remove('selected');
        } else {
            selectedReportIds.add(reportId);
            reportItem.classList.add('selected');
        }
        
        updateSelectionUI();
    }

    function updateSelectionUI() {
        const count = selectedReportIds.size;
        
        // Update selected count badge
        const countBadge = document.getElementById('selectedReportsCount');
        if (countBadge) {
            if (count > 0) {
                countBadge.textContent = count;
                countBadge.style.display = 'inline-block';
            } else {
                countBadge.style.display = 'none';
            }
        }
        
        // Update batch actions
        const batchActions = document.getElementById('batchActions');
        const selectedCountText = document.getElementById('selectedCountText');
        if (batchActions && selectedCountText) {
            if (count > 0) {
                batchActions.style.display = 'block';
                selectedCountText.textContent =
                    count + ' document' + (count !== 1 ? 's' : '') + ' selected';

            } else {
                batchActions.style.display = 'none';
            }
        }
        
        // Update submit button
        const submitExistingBtn = document.getElementById('submitExistingBtn');
        if (submitExistingBtn) {
            if (count > 0) {
                submitExistingBtn.style.display = 'inline-block';
                submitExistingBtn.innerHTML =
                    '<i class="fas fa-paper-plane me-2"></i>Attach ' +
                    count + ' Document' + (count !== 1 ? 's' : '');

            } else {
                submitExistingBtn.style.display = 'none';
            }
        }
    }

    function selectAllReports() {
        const checkboxes = document.querySelectorAll('.report-checkbox');
        checkboxes.forEach(checkbox => {
            const reportId = parseInt(checkbox.value);
            if (!checkbox.checked) {
                checkbox.checked = true;
                selectedReportIds.add(reportId);
                checkbox.closest('.report-item').classList.add('selected');
            }
        });
        updateSelectionUI();
    }

    function clearAllSelections() {
        selectedReportIds.clear();
        const checkboxes = document.querySelectorAll('.report-checkbox');
        checkboxes.forEach(checkbox => {
            checkbox.checked = false;
            checkbox.closest('.report-item').classList.remove('selected');
        });
        updateSelectionUI();
    }

    function submitSelectedReports() {
        if (selectedReportIds.size === 0) {
            alert('Please select at least one document to attach.');
            return;
        }
        
        // Create hidden inputs for selected report IDs
        const form = document.getElementById('existingReportsForm');
        form.innerHTML = '';
        
        // Add hidden inputs for each selected report
        selectedReportIds.forEach(reportId => {
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = 'selectedReportIds';
            input.value = reportId;
            form.appendChild(input);
        });
        
        // Add other hidden inputs
        const fields = [
            { name: 'labRequestId', value: '<%= labRequestId != null ? labRequestId : "" %>' },
            { name: 'patientId', value: '<%= patientId != null ? patientId : "" %>' },
            { name: 'appointmentId', value: '<%= appointmentId != null ? appointmentId : "" %>' }
        ];
        
        fields.forEach(field => {
            const input = document.createElement('input');
            input.type = 'hidden';
            input.name = field.name;
            input.value = field.value;
            form.appendChild(input);
        });
        
        if (confirm(
        	    'Are you sure you want to attach ' +
        	    selectedReportIds.size +
        	    ' selected document(s) to this visit?'
        	)) {

            const submitBtn = document.getElementById('submitExistingBtn');
            if (submitBtn) {
                submitBtn.disabled = true;
                submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Attaching...';
            }
            
            form.submit();
        }
    }

    // Load existing reports
    function loadExistingReports() {
        const patientId = '<%= patientId != null ? patientId : "" %>';
        if (!patientId) {
            console.error("Patient ID missing");
            return;
        }

        fetch('GetExistingLabReports?patientId=' + patientId)
            .then(response => {
                if (!response.ok) throw new Error(`HTTP error ${response.status}`);
                return response.json();
            })
            .then(data => {
                displayExistingReports(data);
            })
            .catch(error => {
                console.error('Error loading reports:', error);
                document.getElementById('existingReports').innerHTML = 
                    '<div class="alert alert-danger">Error loading documents: ' + error.message + '</div>';
            });
    }

    // Display existing reports
    function displayExistingReports(reports) {
        const container = document.getElementById('existingReports');
        const noReports = document.getElementById('noReports');

        if (!reports || reports.length === 0) {
            if (container) container.style.display = 'none';
            if (noReports) noReports.style.display = 'block';
            return;
        }

        existingReports = reports;
        
        if (container) {
            container.style.display = 'block';
            container.innerHTML = '';
        }
        if (noReports) noReports.style.display = 'none';

        // Add select all checkbox
        const selectAllDiv = document.createElement('div');
        selectAllDiv.className = 'mb-3';
        selectAllDiv.innerHTML =
            '<div class="form-check">' +
                '<input class="form-check-input" type="checkbox" id="selectAllCheckbox" onclick="selectAllReports()">' +
                '<label class="form-check-label" for="selectAllCheckbox">' +
                    '<strong>Select All Documents</strong>' +
                '</label>' +
            '</div>';

        container.appendChild(selectAllDiv);

        // Add reports
        reports.forEach(report => {
            const statusClass = getStatusClass(report.status);
            const reportItem = document.createElement('div');
            reportItem.className = 'report-item';
            reportItem.innerHTML =
                '<div class="d-flex justify-content-between align-items-center">' +
                    '<div class="d-flex align-items-center">' +
                        '<div class="form-check me-3">' +
                            '<input class="form-check-input report-checkbox" type="checkbox" ' +
                            'value="' + report.id + '" onchange="toggleReportSelection(' + report.id + ', this)">' +
                        '</div>' +
                        '<div>' +
                            '<h6 class="mb-1 d-flex align-items-center">' +
                                '<i class="fas ' + getFileIconFromName(report.fileName) + ' me-2 text-primary"></i>' +
                                report.fileName +
                            '</h6>' +
                            '<div class="text-muted small">' +
                                '<i class="far fa-calendar me-1"></i>' + report.uploadedDate +
                                '<i class="fas fa-user ms-3 me-1"></i>' + (report.uploadedBy || 'You') +
                            '</div>' +
                        '</div>' +
                    '</div>' +
                '</div>';

            container.appendChild(reportItem);
        });
    }

    // View existing report
    function viewExistingReport(reportId) {
        const report = existingReports.find(r => r.id == reportId);
        if (!report) return;

        fetch('GetLabReportById?reportId=' + reportId)
            .then(res => res.json())
            .then(data => {
                if (data.base64Image) {
                    showPreviewModal(
                        data.fileName,
                        data.base64Image,
                        data.mimeType
                    );
                } else {
                    alert('Preview not available for this document.');
                }
            })
            .catch(err => {
                console.error('Error loading preview:', err);
                alert('Unable to load preview. Please try downloading the document.');
            });
    }

    function downloadExistingReport(reportId) {
        // Create download link
        const link = document.createElement('a');
        link.href = 'DownloadReportServlet?reportId=' + reportId;
        link.download = '';
        document.body.appendChild(link);
        link.click();
        document.body.removeChild(link);
    }

    function showPreviewModal(fileName, base64, mimeType) {
        const modal = new bootstrap.Modal(document.getElementById('previewModal'));
        const image = document.getElementById('modalImage');
        const pdfBox = document.getElementById('modalPdf');
        const download = document.getElementById('downloadLink');
        const pdfDownload = document.getElementById('pdfDownloadLink');

        image.style.display = 'none';
        pdfBox.style.display = 'none';

        const dataUrl = 'data:' + mimeType + ';base64,' + base64;

        if (mimeType.startsWith('image/')) {
            image.src = dataUrl;
            image.style.display = 'block';
            if (download) {
                download.href = dataUrl;
                download.download = fileName;
            }
        } else if (mimeType.includes('pdf')) {
            pdfBox.style.display = 'block';
            if (pdfDownload) {
                pdfDownload.href = dataUrl;
                pdfDownload.download = fileName;
            }
        }

        modal.show();
    }

    function getStatusClass(status) {
        switch(status) {
            case 'completed': return 'bg-success';
            case 'processing': return 'bg-warning';
            case 'requested': return 'bg-info';
            default: return 'bg-secondary';
        }
    }

    function getFileIconFromName(fileName) {
        if (fileName.toLowerCase().endsWith('.pdf')) return 'fa-file-pdf';
        if (fileName.toLowerCase().match(/\.(doc|docx)$/)) return 'fa-file-word';
        if (fileName.toLowerCase().match(/\.(jpg|jpeg|png|gif|bmp)$/)) return 'fa-image';
        return 'fa-file';
    }

    // Show success screen
    function showSuccessScreen() {
        document.getElementById('successScreen').style.display = 'block';
        const uploadTab = document.getElementById('upload-tab');
        const existingTab = document.getElementById('existing-tab');
        if (uploadTab) uploadTab.style.display = 'none';
        if (existingTab) existingTab.style.display = 'none';
    }

    function uploadAnother() {
        document.getElementById('successScreen').style.display = 'none';
        const uploadTab = new bootstrap.Tab(document.getElementById('upload-tab'));
        uploadTab.show();
        
        // Reset form
        document.getElementById('uploadForm').reset();
        selectedFiles = [];
        document.getElementById('mainPreview').style.display = 'none';
        document.getElementById('selectedFiles').innerHTML = '';
        document.getElementById('submitBtn').disabled = true;
        updateStats();
    }

    function switchToUploadTab() {
        const uploadTab = new bootstrap.Tab(document.getElementById('upload-tab'));
        uploadTab.show();
    }

    // Form submission with progress
    const uploadForm = document.getElementById('uploadForm');
    if (uploadForm) {
        uploadForm.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const submitBtn = document.getElementById('submitBtn');
            const progressContainer = document.getElementById('progressContainer');
            const progressBar = document.getElementById('progressBar');
            
            if (!submitBtn || !progressContainer || !progressBar) return;
            
            progressContainer.style.display = 'block';
            submitBtn.disabled = true;
            submitBtn.innerHTML = '<i class="fas fa-spinner fa-spin me-2"></i>Uploading...';

            let progress = 0;
            const interval = setInterval(() => {
                progress += Math.random() * 20;
                if (progress >= 95) {
                    progress = 95;
                }
                progressBar.style.width = progress + '%';
            }, 100);

            // Simulate upload completion
            setTimeout(() => {
                clearInterval(interval);
                progressBar.style.width = '100%';
                setTimeout(() => {
                    uploadForm.submit();
                }, 500);
            }, 2000);
        });
    }

    // Event listeners
    document.addEventListener('DOMContentLoaded', function() {
        <% if ("success".equals(uploadStatus)) { %>
            setTimeout(() => {
                showSuccessScreen();
                loadExistingReports();
            }, 500);
        <% } %>
        
        const activeTab = document.querySelector('.nav-link.active');
        if (activeTab && activeTab.id === 'existing-tab') {
            loadExistingReports();
        }
        
        // Tab change listener
        const existingTab = document.getElementById('existing-tab');
        if (existingTab) {
            existingTab.addEventListener('shown.bs.tab', () => {
                loadExistingReports();
                selectedReportIds.clear();
                updateSelectionUI();
            });
        }
    });

    // Close full preview on ESC key
    document.addEventListener('keydown', (e) => {
        if (e.key === 'Escape') {
            closeFullPreview();
        }
    });
</script>

</body>
</html>