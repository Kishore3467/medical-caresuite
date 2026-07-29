<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.io.*, java.util.Base64, java.net.URI" %>
<%@ page import="java.net.http.HttpClient, java.net.http.HttpRequest, java.net.http.HttpResponse" %>
<%@ page import="javax.servlet.http.Part" %>
<%@ page import="org.json.*" %>

<%
    // TODO: put your real key here or read from env/config
    String OPENAI_API_KEY = "sk-**********************************************************************************";

    String analysisResult = null;
    String errorMessage = null;

    // Handle POST (when user clicks Analyze)
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        try {
            Part filePart = request.getPart("drugImage");
            if (filePart == null || filePart.getSize() == 0) {
                errorMessage = "Please select an image file.";
            } else {
                // Read image bytes
                ByteArrayOutputStream baos = new ByteArrayOutputStream();
                try (InputStream is = filePart.getInputStream()) {
                    byte[] buffer = new byte[8192];
                    int len;
                    while ((len = is.read(buffer)) != -1) {
                        baos.write(buffer, 0, len);
                    }
                }
                byte[] imageBytes = baos.toByteArray();
                String base64Image = Base64.getEncoder().encodeToString(imageBytes);

                // Build JSON body for OpenAI Chat Completions with image
                JSONObject imageUrl = new JSONObject();
                // assuming JPEG; you can detect content type from filePart.getContentType()
                imageUrl.put("url", "data:image/jpeg;base64," + base64Image);

                JSONObject imageObj = new JSONObject();
                imageObj.put("type", "image_url");
                imageObj.put("image_url", imageUrl);

                JSONObject textObj = new JSONObject();
                textObj.put("type", "text");
                textObj.put("text",
                    "You are a medical information assistant. " +
                    "Analyze the medicine or Medicine visible in this image. " +
                    "Identify the Medicine name (brand and generic if possible) and provide GENERAL information only:\n" +
                    "- What is it used for?\n" +
                    "- Common dosage forms (do NOT give specific dose for this patient).\n" +
                    "- Common side effects.\n" +
                    "- Any major warnings or precautions.\n" +
                    "IMPORTANT: Do NOT give personal medical advice or dosing instructions. " +
                    "Add a short disclaimer at the end: 'This is general information only. Please consult a doctor or pharmacist for personal advice.'"
                );

                org.json.JSONArray contentArr = new org.json.JSONArray();
                contentArr.put(textObj);
                contentArr.put(imageObj);

                JSONObject messageObj = new JSONObject();
                messageObj.put("role", "user");
                messageObj.put("content", contentArr);

                org.json.JSONArray messagesArr = new org.json.JSONArray();
                messagesArr.put(messageObj);

                JSONObject body = new JSONObject();
                body.put("model", "gpt-4.1-mini");   // vision-capable model
                body.put("messages", messagesArr);
                body.put("max_tokens", 500);

                String requestBody = body.toString();

                // Create HTTP client and request
                HttpClient client = HttpClient.newHttpClient();

                HttpRequest httpRequest = HttpRequest.newBuilder()
                    .uri(URI.create("https://api.openai.com/v1/chat/completions"))
                    .header("Authorization", "Bearer " + OPENAI_API_KEY)
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(requestBody))
                    .build();

                HttpResponse<String> apiResponse = client.send(httpRequest, HttpResponse.BodyHandlers.ofString());

                if (apiResponse.statusCode() == 200) {
                    JSONObject json = new JSONObject(apiResponse.body());
                    org.json.JSONArray choices = json.getJSONArray("choices");
                    if (choices.length() > 0) {
                        JSONObject firstChoice = choices.getJSONObject(0);
                        JSONObject message = firstChoice.getJSONObject("message");
                        analysisResult = message.getString("content");
                    } else {
                        errorMessage = "No response from AI. Please try again.";
                    }
                } else {
                    errorMessage = "API error: " + apiResponse.statusCode() + " - " + apiResponse.body();
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            errorMessage = "Failed to process image or contact AI: " + e.getMessage();
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>CareSuite AI - Medicine Image Analyzer</title>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        :root {
            --primary: #3a86ff;
            --primary-dark: #2667cc;
            --secondary: #8338ec;
            --success: #38b000;
            --danger: #ff006e;
            --warning: #ffbe0b;
            --light: #f8f9fa;
            --dark: #212529;
            --gray: #6c757d;
            --gray-light: #e9ecef;
            --border-radius: 16px;
            --box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
            --box-shadow-hover: 0 15px 40px rgba(0, 0, 0, 0.12);
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #f5f7fa 0%, #e4edf5 100%);
            color: var(--dark);
            line-height: 1.6;
            min-height: 100vh;
            padding: 20px;
        }

        .container {
            max-width: 900px;
            margin: 0 auto;
        }

        .header {
            text-align: center;
            margin-bottom: 40px;
            padding-top: 20px;
        }

        .logo {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 15px;
            margin-bottom: 15px;
        }

        .logo-icon {
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: white;
            width: 60px;
            height: 60px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            box-shadow: 0 5px 15px rgba(58, 134, 255, 0.3);
        }

        .logo-text h1 {
            font-size: 2.5rem;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
            font-weight: 800;
            letter-spacing: -0.5px;
        }

        .logo-text p {
            color: var(--gray);
            font-size: 1.1rem;
            margin-top: 5px;
        }

        .header p {
            font-size: 1.1rem;
            color: var(--gray);
            max-width: 700px;
            margin: 0 auto 30px;
        }

        .card {
            background: white;
            border-radius: var(--border-radius);
            box-shadow: var(--box-shadow);
            padding: 40px;
            margin-bottom: 30px;
            transition: var(--transition);
            border: 1px solid rgba(0, 0, 0, 0.05);
        }

        .card:hover {
            box-shadow: var(--box-shadow-hover);
        }

        .card-title {
            font-size: 1.5rem;
            color: var(--dark);
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .card-title i {
            color: var(--primary);
        }

        .upload-area {
            border: 3px dashed var(--gray-light);
            border-radius: 12px;
            padding: 50px 20px;
            text-align: center;
            cursor: pointer;
            transition: var(--transition);
            margin-bottom: 25px;
            background: var(--light);
        }

        .upload-area:hover {
            border-color: var(--primary);
            background: rgba(58, 134, 255, 0.02);
        }

        .upload-area.dragover {
            border-color: var(--primary);
            background: rgba(58, 134, 255, 0.05);
        }

        .upload-icon {
            font-size: 60px;
            color: var(--primary);
            margin-bottom: 20px;
        }

        .upload-text h3 {
            font-size: 1.4rem;
            margin-bottom: 10px;
            color: var(--dark);
        }

        .upload-text p {
            color: var(--gray);
            margin-bottom: 20px;
        }

        .browse-btn {
            display: inline-block;
            background: var(--primary);
            color: white;
            padding: 12px 28px;
            border-radius: 50px;
            font-weight: 600;
            cursor: pointer;
            transition: var(--transition);
            border: none;
            font-size: 1rem;
        }

        .browse-btn:hover {
            background: var(--primary-dark);
            transform: translateY(-3px);
            box-shadow: 0 7px 15px rgba(58, 134, 255, 0.3);
        }

        input[type="file"] {
            display: none;
        }

        .file-info {
            display: flex;
            align-items: center;
            justify-content: space-between;
            background: var(--light);
            padding: 15px 20px;
            border-radius: 12px;
            margin-top: 20px;
            display: none;
        }

        .file-info.show {
            display: flex;
        }

        .file-details {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .file-icon {
            color: var(--primary);
            font-size: 24px;
        }

        .file-name {
            font-weight: 600;
        }

        .file-size {
            color: var(--gray);
            font-size: 0.9rem;
        }

        .remove-file {
            background: none;
            border: none;
            color: var(--danger);
            cursor: pointer;
            font-size: 1.2rem;
            transition: var(--transition);
        }

        .remove-file:hover {
            transform: scale(1.1);
        }

        .btn-submit {
            width: 100%;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: white;
            border: none;
            padding: 18px;
            border-radius: 12px;
            font-size: 1.1rem;
            font-weight: 700;
            cursor: pointer;
            transition: var(--transition);
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            margin-top: 20px;
        }

        .btn-submit:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 25px rgba(58, 134, 255, 0.4);
        }

        .btn-submit:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        .loading {
            display: none;
            text-align: center;
            padding: 30px;
        }

        .loading.show {
            display: block;
        }

        .spinner {
            width: 50px;
            height: 50px;
            border: 5px solid var(--gray-light);
            border-top: 5px solid var(--primary);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }

        @keyframes spin {
            0% { transform: rotate(0deg); }
            100% { transform: rotate(360deg); }
        }

        .result-container {
            display: none;
        }

        .result-container.show {
            display: block;
        }

        .result-card {
            background: linear-gradient(135deg, #f8fffe 0%, #f0f9ff 100%);
            border-left: 5px solid var(--success);
            padding: 30px;
            border-radius: 12px;
            margin-top: 20px;
            animation: fadeIn 0.5s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .result-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 20px;
        }

        .result-title {
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 1.3rem;
            color: var(--dark);
        }

        .result-title i {
            color: var(--success);
        }

        .result-content {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.03);
            white-space: pre-wrap;
            line-height: 1.7;
            max-height: 400px;
            overflow-y: auto;
        }

        .disclaimer {
            background: rgba(255, 190, 11, 0.1);
            border-left: 4px solid var(--warning);
            padding: 18px;
            border-radius: 8px;
            margin-top: 25px;
            display: flex;
            gap: 12px;
        }

        .disclaimer i {
            color: var(--warning);
            font-size: 1.3rem;
            margin-top: 3px;
        }

        .disclaimer p {
            font-size: 0.95rem;
            color: #856404;
        }

        .error-card {
            background: linear-gradient(135deg, #fff5f5 0%, #ffeaea 100%);
            border-left: 5px solid var(--danger);
            padding: 25px;
            border-radius: 12px;
            margin-top: 20px;
            animation: fadeIn 0.5s ease;
        }

        .error-header {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 15px;
            color: var(--danger);
        }

        .error-content {
            color: #721c24;
            background: rgba(255, 255, 255, 0.7);
            padding: 15px;
            border-radius: 8px;
            white-space: pre-wrap;
        }

        .features {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 25px;
            margin-top: 40px;
        }

        .feature {
            background: white;
            padding: 25px;
            border-radius: 12px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
            transition: var(--transition);
        }

        .feature:hover {
            transform: translateY(-10px);
            box-shadow: 0 15px 30px rgba(0, 0, 0, 0.1);
        }

        .feature-icon {
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            width: 70px;
            height: 70px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            margin: 0 auto 20px;
            color: white;
            font-size: 28px;
        }

        .feature h3 {
            margin-bottom: 10px;
            color: var(--dark);
        }

        .feature p {
            color: var(--gray);
            font-size: 0.95rem;
        }

        footer {
            text-align: center;
            padding: 30px 0;
            color: var(--gray);
            font-size: 0.9rem;
            margin-top: 40px;
            border-top: 1px solid var(--gray-light);
        }

        @media (max-width: 768px) {
            .container {
                padding: 10px;
            }
            
            .card {
                padding: 25px;
            }
            
            .logo-text h1 {
                font-size: 2rem;
            }
            
            .features {
                grid-template-columns: 1fr;
            }
            
            .upload-area {
                padding: 30px 15px;
            }
        }
    </style>
</head>
<body>
    <div class="container">
        <header class="header">
            <div class="logo">
                <div class="logo-icon">
                    <i class="fas fa-heartbeat fa-beat-fade"></i>
                </div>
                <div class="logo-text">
                    <h1>CareSuite AI</h1>
                    <p>AI-Powered Medicine Identification & Information</p>
                </div>
            </div>
            <p>Upload a clear photo of a medicine package, pill, or strip. Our AI will analyze it and provide general medical information.</p>
        </header>

        <main>
            <div class="card">
                <h2 class="card-title"><i class="fas fa-upload"></i> Upload Medicine Image</h2>
                
                <div class="upload-area" id="uploadArea">
                    <div class="upload-icon">
                        <i class="fas fa-cloud-upload-alt"></i>
                    </div>
                    <div class="upload-text">
                        <h3>Drag & Drop or Click to Browse</h3>
                        <p>Supported formats: JPEG, PNG, WebP. Max file size: 10MB</p>
                        <label for="drugImage" class="browse-btn">
                            <i class="fas fa-folder-open"></i> Choose Image File
                        </label>
                    </div>
                </div>
                
                <div class="file-info" id="fileInfo">
                    <div class="file-details">
                        <i class="fas fa-file-image file-icon"></i>
                        <div>
                            <div class="file-name" id="fileName">No file selected</div>
                            <div class="file-size" id="fileSize">0 KB</div>
                        </div>
                    </div>
                    <button class="remove-file" id="removeFile">
                        <i class="fas fa-times"></i>
                    </button>
                </div>
                
                <!-- Important: action must match your web.xml mapping -->
                <form method="post" action="drugAnalyzer" enctype="multipart/form-data" id="uploadForm">
                    <input type="file" name="drugImage" id="drugImage" accept="image/*" required>
                    <button type="submit" class="btn-submit" id="submitBtn">
                        <i class="fas fa-search"></i> Analyze Medicine Image
                    </button>
                </form>
                
                <div class="loading" id="loading">
                    <div class="spinner"></div>
                    <p>Analyzing medicine image with AI. Please wait...</p>
                </div>
            </div>
            
            <div class="result-container" id="resultContainer">
                <div class="card">
                    <div class="result-card">
                        <div class="result-header">
                            <h3 class="result-title">
                                <i class="fas fa-check-circle"></i> Analysis Complete
                            </h3>
                            <button class="browse-btn" onclick="resetForm()">
                                <i class="fas fa-sync-alt"></i> Analyze Another
                            </button>
                        </div>
                        
                        <div class="result-content" id="resultContent">
                            <% if (analysisResult != null) { %>
                                <%= analysisResult %>
                            <% } %>
                        </div>
                        
                        <div class="disclaimer">
                            <i class="fas fa-exclamation-triangle"></i>
                            <p><strong>Important Disclaimer:</strong> This AI-generated information is for general educational purposes only. It is not a substitute for professional medical advice, diagnosis, or treatment. Always consult with a qualified healthcare provider regarding any medical condition or before starting any new treatment.</p>
                        </div>
                    </div>
                </div>
            </div>
            
            <% if (errorMessage != null) { %>
                <div class="error-card">
                    <div class="error-header">
                        <i class="fas fa-exclamation-circle"></i>
                        <h3>Analysis Error</h3>
                    </div>
                    <div class="error-content">
                        <%= errorMessage %>
                    </div>
                    <button class="browse-btn" style="margin-top: 15px;" onclick="resetForm()">
                        <i class="fas fa-redo"></i> Try Again
                    </button>
                </div>
            <% } %>
            
            <div class="features">
                <div class="feature">
                    <div class="feature-icon">
                        <i class="fas fa-camera"></i>
                    </div>
                    <h3>Easy Upload</h3>
                    <p>Simply take a photo or upload an existing image of your medicine for analysis.</p>
                </div>
                
                <div class="feature">
                    <div class="feature-icon">
                        <i class="fas fa-robot"></i>
                    </div>
                    <h3>AI-Powered</h3>
                    <p>Utilizes advanced AI vision models to accurately identify medicines from images.</p>
                </div>
                
                <div class="feature">
                    <div class="feature-icon">
                        <i class="fas fa-info-circle"></i>
                    </div>
                    <h3>Detailed Information</h3>
                    <p>Get comprehensive details about usage, dosage forms, side effects, and precautions.</p>
                </div>
            </div>
        </main>
        
        <footer>
            <p>CareSuite AI &copy; 2023 | For Educational Purposes Only | Always Consult Healthcare Professionals</p>
            <p style="margin-top: 10px; font-size: 0.8rem;">This tool uses AI to provide general medicine information. It does not provide medical advice.</p>
        </footer>
    </div>

    <script>
        document.addEventListener('DOMContentLoaded', function() {
            const drugImageInput = document.getElementById('drugImage');
            const uploadArea = document.getElementById('uploadArea');
            const fileInfo = document.getElementById('fileInfo');
            const fileName = document.getElementById('fileName');
            const fileSize = document.getElementById('fileSize');
            const removeFileBtn = document.getElementById('removeFile');
            const submitBtn = document.getElementById('submitBtn');
            const loading = document.getElementById('loading');
            const uploadForm = document.getElementById('uploadForm');
            const resultContainer = document.getElementById('resultContainer');
            const resultContent = document.getElementById('resultContent');
            
            // Check if we have results from server-side processing
            <% if (analysisResult != null) { %>
                resultContainer.classList.add('show');
            <% } %>
            
            // File upload area drag and drop
            uploadArea.addEventListener('click', () => drugImageInput.click());
            
            uploadArea.addEventListener('dragover', (e) => {
                e.preventDefault();
                uploadArea.classList.add('dragover');
            });
            
            uploadArea.addEventListener('dragleave', () => {
                uploadArea.classList.remove('dragover');
            });
            
            uploadArea.addEventListener('drop', (e) => {
                e.preventDefault();
                uploadArea.classList.remove('dragover');
                
                if (e.dataTransfer.files.length) {
                    drugImageInput.files = e.dataTransfer.files;
                    updateFileInfo();
                }
            });
            
            // When file is selected via input
            drugImageInput.addEventListener('change', updateFileInfo);
            
            // Remove file button
            removeFileBtn.addEventListener('click', (e) => {
                e.preventDefault();
                drugImageInput.value = '';
                fileInfo.classList.remove('show');
                submitBtn.disabled = true;
            });
            
            // Form submission
            uploadForm.addEventListener('submit', function() {
                if (drugImageInput.files.length === 0) {
                    alert('Please select an image file first.');
                    return false;
                }
                
                // Show loading, hide submit button
                submitBtn.style.display = 'none';
                loading.classList.add('show');
                
                // Hide any previous results
                resultContainer.classList.remove('show');
                
                return true;
            });
            
            // Function to update file info display
            function updateFileInfo() {
                if (drugImageInput.files.length > 0) {
                    const file = drugImageInput.files[0];
                    fileName.textContent = file.name;
                    
                    // Format file size
                    const sizeInKB = (file.size / 1024).toFixed(1);
                    const sizeInMB = (file.size / (1024 * 1024)).toFixed(1);
                    
                    if (file.size < 1024 * 1024) {
                        fileSize.textContent = `${sizeInKB} KB`;
                    } else {
                        fileSize.textContent = `${sizeInMB} MB`;
                    }
                    
                    fileInfo.classList.add('show');
                    submitBtn.disabled = false;
                }
            }
            
            // Auto-show file info if file is already selected (on page refresh with error)
            if (drugImageInput.files.length > 0) {
                updateFileInfo();
            }
        });
        
        // Function to reset the form (called from buttons)
        function resetForm() {
            document.getElementById('drugImage').value = '';
            document.getElementById('fileInfo').classList.remove('show');
            document.getElementById('submitBtn').disabled = true;
            document.getElementById('submitBtn').style.display = 'flex';
            document.getElementById('loading').classList.remove('show');
            document.getElementById('resultContainer').classList.remove('show');
            
            // Scroll to top
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }
    </script>
</body>
</html>