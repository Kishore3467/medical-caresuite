<%@ page import="java.io.*, java.net.*, org.json.*, java.nio.charset.StandardCharsets" %>
<%@ page contentType="text/html; charset=UTF-8" %>
<%
String statusClass = "status-error";
String statusText = "Not Checked";
boolean isActive = false;
%>


<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hospital Identity Verification | NHS ODS Check</title>
    <style>
        :root {
            --primary: #8CB369;
            --primary-light: rgba(50, 185, 95, 0.1);
            --primary-dark: rgba(50, 185, 95, 0.2);
            --secondary: #32B95F;
            --success: #32B95F;
            --warning: #F4A261;
            --danger: #E76F51;
            --background-light: #FFFFFF;
            --background-dark: #0F172A;
            --background-card: #FFFFFF;
            --text-light: #1e293b;
            --text-dark: #e2e8f0;
            --text-primary: #1e293b;
            --border-light: #e2e8f0;
            --border-dark: #334155;
            --border-color: #e2e8f0;
            --gray-100: #f8fafc;
            --gray-200: #e2e8f0;
            --gray-300: #cbd5e1;
            --gray-400: #94a3b8;
            --gray-500: #64748b;
            --gray-600: #475569;
            --gray-700: #334155;
            --gray-800: #1e293b;
            --gray-900: #0f172a;
            --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
            --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1);
            --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1);
            --shadow-xl: 0 20px 25px -5px rgba(0, 0, 0, 0.1);
            --shadow-primary: 0 10px 15px -3px rgba(50, 185, 95, 0.2);
        }
        
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
            background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%);
            color: var(--text-primary);
            line-height: 1.6;
            min-height: 100vh;
            padding: 20px;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        
        /* Header Styles */
        .header {
            display: flex;
            align-items: center;
            gap: 20px;
            padding: 30px 0;
            margin-bottom: 30px;
            border-bottom: 1px solid var(--border-color);
        }
        
        .logo {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-weight: 700;
            font-size: 24px;
            box-shadow: var(--shadow-md);
        }
        
        .logo span {
            font-weight: 800;
        }
        
        .header-content h1 {
            font-size: 32px;
            font-weight: 700;
            color: var(--gray-800);
            margin-bottom: 8px;
            letter-spacing: -0.5px;
        }
        
        .header-content p {
            color: var(--gray-500);
            font-size: 16px;
        }
        
        /* Main Layout */
        .main-content {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 30px;
            margin-bottom: 40px;
        }
        
        @media (max-width: 768px) {
            .main-content {
                grid-template-columns: 1fr;
                gap: 20px;
            }
        }
        
        /* Cards */
        .card {
            background: var(--background-card);
            border-radius: 16px;
            padding: 40px;
            box-shadow: var(--shadow-xl);
            border: 1px solid var(--border-color);
            transition: all 0.3s ease;
        }
        
        .card:hover {
            box-shadow: var(--shadow-xl), var(--shadow-primary);
        }
        
        /* Form Card */
        .card-title {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 30px;
        }
        
        .card-icon {
            width: 50px;
            height: 50px;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            color: white;
            font-size: 24px;
            box-shadow: var(--shadow-md);
        }
        
        .card-title h2 {
            font-size: 24px;
            font-weight: 600;
            color: var(--gray-800);
        }
        
        .form-group {
            margin-bottom: 25px;
        }
        
        .form-group label {
            display: block;
            font-weight: 500;
            color: var(--gray-700);
            margin-bottom: 10px;
            font-size: 15px;
        }
        
        .input-field {
            width: 100%;
            padding: 16px 20px;
            border: 2px solid var(--border-color);
            border-radius: 12px;
            font-size: 16px;
            transition: all 0.3s ease;
            background: white;
            color: var(--gray-800);
        }
        
        .input-field:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(140, 179, 105, 0.1);
        }
        
        .input-field::placeholder {
            color: var(--gray-400);
        }
        
        .btn-submit {
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: white;
            border: none;
            padding: 18px 40px;
            border-radius: 12px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
            display: flex;
            align-items: center;
            gap: 12px;
            width: 100%;
            justify-content: center;
            box-shadow: var(--shadow-md);
            letter-spacing: 0.5px;
        }
        
        .btn-submit:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-xl), var(--shadow-primary);
        }
        
        .btn-submit:active {
            transform: translateY(0);
        }
        
        /* Results Section */
        .result-header {
            display: flex;
            align-items: center;
            gap: 15px;
            margin-bottom: 30px;
        }
        
        .result-status {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 10px 24px;
            border-radius: 50px;
            font-weight: 600;
            font-size: 14px;
            margin-left: auto;
            letter-spacing: 0.3px;
            box-shadow: var(--shadow-sm);
        }
        
        .status-active {
            background: rgba(50, 185, 95, 0.1);
            color: var(--success);
            border: 1px solid rgba(50, 185, 95, 0.2);
        }
        
        .status-inactive {
            background: rgba(244, 162, 97, 0.1);
            color: var(--warning);
            border: 1px solid rgba(244, 162, 97, 0.2);
        }
        
        .status-error {
            background: rgba(231, 111, 81, 0.1);
            color: var(--danger);
            border: 1px solid rgba(231, 111, 81, 0.2);
        }
        
        .details-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
            margin-bottom: 35px;
        }
        
        @media (max-width: 640px) {
            .details-grid {
                grid-template-columns: 1fr;
            }
        }
        
        .detail-item {
            background: var(--gray-100);
            padding: 20px;
            border-radius: 12px;
            border: 1px solid var(--border-color);
        }
        
        .detail-item h4 {
            font-size: 13px;
            color: var(--gray-500);
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin-bottom: 8px;
        }
        
        .detail-item p {
            font-size: 18px;
            font-weight: 600;
            color: var(--gray-800);
            line-height: 1.4;
        }
        
        /* Verification Section */
        .verification-section {
            border-top: 1px solid var(--border-color);
            padding-top: 30px;
        }
        
        .verification-section h3 {
            font-size: 20px;
            font-weight: 600;
            color: var(--gray-800);
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .verification-item {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 20px;
            background: var(--gray-100);
            border-radius: 12px;
            margin-bottom: 15px;
            border: 1px solid var(--border-color);
            transition: all 0.2s ease;
        }
        
        .verification-item:hover {
            transform: translateX(5px);
            border-color: var(--primary-light);
        }
        
        .verification-icon {
            width: 44px;
            height: 44px;
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }
        
        .verification-success {
            background: rgba(50, 185, 95, 0.1);
            color: var(--success);
            border: 1px solid rgba(50, 185, 95, 0.2);
        }
        
        .verification-pending {
            background: rgba(244, 162, 97, 0.1);
            color: var(--warning);
            border: 1px solid rgba(244, 162, 97, 0.2);
        }
        
        .verification-error {
            background: rgba(231, 111, 81, 0.1);
            color: var(--danger);
            border: 1px solid rgba(231, 111, 81, 0.2);
        }
        
        .verification-info h4 {
            font-weight: 600;
            color: var(--gray-800);
            margin-bottom: 5px;
            font-size: 16px;
        }
        
        .verification-info p {
            color: var(--gray-500);
            font-size: 14px;
        }
        
        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
            color: var(--gray-500);
        }
        
        .empty-state-icon {
            font-size: 64px;
            margin-bottom: 20px;
            opacity: 0.7;
        }
        
        .empty-state h3 {
            font-size: 20px;
            font-weight: 600;
            color: var(--gray-700);
            margin-bottom: 10px;
        }
        
        .empty-state p {
            max-width: 400px;
            margin: 0 auto;
        }
        
        /* Footer */
        .footer {
            text-align: center;
            padding: 30px 0;
            color: var(--gray-500);
            font-size: 14px;
            border-top: 1px solid var(--border-color);
            margin-top: 40px;
        }
        
        .footer p {
            margin-bottom: 8px;
        }
        
        .footer small {
            font-size: 12px;
            opacity: 0.7;
        }
        
        /* Loading Animation */
        .loading {
            display: none;
            text-align: center;
            padding: 40px;
        }
        
        .loading.active {
            display: block;
        }
        
        .spinner {
            width: 50px;
            height: 50px;
            border: 3px solid var(--gray-200);
            border-top-color: var(--primary);
            border-radius: 50%;
            animation: spin 1s linear infinite;
            margin: 0 auto 20px;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
        
        .loading p {
            color: var(--gray-600);
            font-weight: 500;
        }
        
        /* Status Indicators */
        .status-indicator {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            font-weight: 500;
            padding: 4px 12px;
            border-radius: 20px;
            background: var(--gray-100);
        }
        
        .status-indicator::before {
            content: '';
            width: 8px;
            height: 8px;
            border-radius: 50%;
            display: inline-block;
        }
        
        .status-indicator.active::before {
            background: var(--success);
        }
        
        .status-indicator.inactive::before {
            background: var(--warning);
        }
        
        .status-indicator.error::before {
            background: var(--danger);
        }
        
        /* Additional Styling */
        .highlight {
            color: var(--primary);
            font-weight: 600;
        }
        
        .text-muted {
            color: var(--gray-500);
        }
        
        .mt-1 { margin-top: 4px; }
        .mt-2 { margin-top: 8px; }
        .mt-3 { margin-top: 12px; }
        .mt-4 { margin-top: 16px; }
        .mt-5 { margin-top: 20px; }
        
        .mb-1 { margin-bottom: 4px; }
        .mb-2 { margin-bottom: 8px; }
        .mb-3 { margin-bottom: 12px; }
        .mb-4 { margin-bottom: 16px; }
        .mb-5 { margin-bottom: 20px; }
    </style>
</head>
<body>
    <div class="container">
        <!-- Header -->
        <div class="header">
            <div class="logo">
                <span>H</span>
            </div>
            <div class="header-content">
                <h1>Hospital Identity Verification</h1>
                <p>Validate NHS ODS Codes • Real-time Organisation Directory Lookup</p>
            </div>
        </div>
        
        <!-- Main Content -->
        <div class="main-content">
            <!-- Left Column: Input Form -->
            <div class="card">
                <div class="card-title">
                    <div class="card-icon">🔍</div>
                    <h2>Verify ODS Code</h2>
                </div>
                
                <form method="get" id="odsForm">
                    <div class="form-group">
                        <label for="odsCode">Enter NHS ODS Code</label>
                        <input type="text" 
                               id="odsCode" 
                               name="ods" 
                               class="input-field" 
                               placeholder="RY833, RTG01, etc."
                               value="<%= request.getParameter("ods") != null ? request.getParameter("ods") : "" %>"
                               required>
                        <div class="text-muted mt-2" style="font-size: 13px;">
                            Enter the 5-6 character ODS code assigned by NHS
                        </div>
                    </div>
                    
                    <button type="submit" class="btn-submit">
                        <span>🔍 Verify ODS Code</span>
                    </button>
                </form>
                
                <div class="loading" id="loading">
                    <div class="spinner"></div>
                    <p>Checking NHS ODS Database...</p>
                </div>
                
                <div class="mt-5" style="border-top: 1px solid var(--border-color); padding-top: 20px;">
                    <h4 style="font-size: 14px; color: var(--gray-600); margin-bottom: 10px;">Example ODS Codes:</h4>
                    <div style="display: flex; gap: 10px; flex-wrap: wrap;">
                        <span class="status-indicator" style="cursor: pointer;" onclick="document.getElementById('odsCode').value='RY833'">RY833</span>
                        <span class="status-indicator" style="cursor: pointer;" onclick="document.getElementById('odsCode').value='RTG01'">RTG01</span>
                        <span class="status-indicator" style="cursor: pointer;" onclick="document.getElementById('odsCode').value='R1A01'">R1A01</span>
                        <span class="status-indicator" style="cursor: pointer;" onclick="document.getElementById('odsCode').value='RJZ01'">RJZ01</span>
                    </div>
                </div>
            </div>
            
            <!-- Right Column: Results Display -->
            <div class="card">
                <div class="result-header">
                    <div class="card-icon">🏥</div>
                    <h2>Verification Results</h2>
                    <%
                        String odsCode = request.getParameter("ods");
                        if (odsCode != null && !odsCode.trim().isEmpty()) {
                            statusClass = "status-error";
                            statusText = "Not Checked";
                    %>
                    <div class="result-status <%= statusClass %>" id="resultStatus">
                        <%= statusText %>
                    </div>
                    <%
                        }
                    %>
                </div>
                
                <%
                    if (odsCode != null && !odsCode.trim().isEmpty()) {
                        try {
                            String apiUrl = "https://directory.spineservices.nhs.uk/ORD/2-0-0/organisations/"
                                    + URLEncoder.encode(odsCode.trim(), "UTF-8");

                            HttpURLConnection conn = (HttpURLConnection) new URL(apiUrl).openConnection();
                            conn.setRequestMethod("GET");
                            conn.setRequestProperty("Accept", "application/json");

                            if (conn.getResponseCode() != 200) {
                                throw new RuntimeException("HTTP Error: " + conn.getResponseCode());
                            }

                            BufferedReader br = new BufferedReader(
                                new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8)
                            );

                            StringBuilder sb = new StringBuilder();
                            String line;
                            while ((line = br.readLine()) != null) {
                                sb.append(line);
                            }
                            br.close();

                            JSONObject root = new JSONObject(sb.toString());
                            JSONObject org = root.getJSONObject("Organisation");

                            String name = org.optString("Name", "N/A");
                            String status = org.optString("Status", "Unknown");
                            String postCode = org.optString("PostCode", "N/A");
                            String lastUpdated = org.optString("LastChangeDate", "N/A");
                            String orgId = org.optString("OrgId", "N/A");
                            String geoLoc = org.optString("GeoLoc", "N/A");

                          isActive = "Active".equalsIgnoreCase(status);
                            statusClass = isActive ? "status-active" : "status-inactive";
                            statusText = isActive ? "✓ Active" : "⚠ Inactive";
                %>
                
                <script>
                    document.getElementById('resultStatus').className = 'result-status <%= statusClass %>';
                    document.getElementById('resultStatus').textContent = '<%= statusText %>';
                </script>
                
                <!-- Details Grid -->
                <div class="details-grid">
                	<div class="detail-item">
                        <h4>ODS Code</h4>
                        <p><span class="highlight"><%= odsCode %></span></p>
                    </div>
                    <div class="detail-item">
                        <h4>Hospital Name</h4>
                        <p><%= name %></p>
                    </div>
                    
                    <div class="detail-item">
                        <h4>Post Code</h4>
                        <p><%= postCode %></p>
                    </div>
                    
                    <div class="detail-item">
                        <h4>Status</h4>
                        <p>
                            <span class="status-indicator <%= isActive ? "active" : "inactive" %>">
                                <%= status %>
                            </span>
                        </p>
                    </div>
                    
                    <div class="detail-item">
                        <h4>Last Updated</h4>
                        <p><%= lastUpdated %></p>
                    </div>
                    <div class="detail-item">
                        <h4>Organisation ID</h4>
                        <p><%= orgId %></p>
                    </div>
                </div>
                
                <!-- Verification Section -->
                <div class="verification-section">
                    <h3>Verification Checks</h3>
                    
                    <div class="verification-item">
                        <div class="verification-icon verification-<%= isActive ? "success" : "pending" %>">
                            <%= isActive ? "✓" : "⏳" %>
                        </div>
                        <div class="verification-info">
                            <h4>NHS ODS Validation</h4>
                            <p><%= isActive ? "ODS code verified and active in NHS Directory" : "ODS found but organisation is not active" %></p>
                        </div>
                    </div>
                    
                    <div class="verification-item">
                        <div class="verification-icon verification-pending">
                            ⏳
                        </div>
                        <div class="verification-info">
                            <h4>CQC Registration Check</h4>
                            <p>Legal compliance verification required</p>
                        </div>
                    </div>
                    
                    <div class="verification-item">
                        <div class="verification-icon verification-pending">
                            ⏳
                        </div>
                        <div class="verification-info">
                            <h4>Bank Account Verification</h4>
                            <p>Financial institution validation pending</p>
                        </div>
                    </div>
                    
                    <div class="verification-item">
                        <div class="verification-icon verification-pending">
                            ⏳
                        </div>
                        <div class="verification-info">
                            <h4>Staff Directory Sync</h4>
                            <p>Healthcare professional registry integration</p>
                        </div>
                    </div>
                </div>
                
                <%
                        } catch (Exception e) {
                %>
                <div class="verification-section">
                    <h3>Verification Failed</h3>
                    
                    <div class="verification-item">
                        <div class="verification-icon verification-error">
                            ✗
                        </div>
                        <div class="verification-info">
                            <h4>API Error</h4>
                            <p><%= e.getMessage() %></p>
                        </div>
                    </div>
                    
                    <div class="mt-4">
                        <div class="detail-item" style="background: rgba(231, 111, 81, 0.05);">
                            <h4>Troubleshooting Tips</h4>
                            <p style="font-size: 14px; font-weight: normal;">
                                1. Check ODS code format (5-6 characters)<br>
                                2. Verify internet connection<br>
                                3. Ensure ODS code exists in NHS directory<br>
                                4. Try again in a few moments
                            </p>
                        </div>
                    </div>
                </div>
                
                <script>
                    document.getElementById('resultStatus').className = 'result-status status-error';
                    document.getElementById('resultStatus').textContent = '✗ Error';
                </script>
                
                <%
                        }
                    } else {
                %>
                <div class="empty-state">
                    <div class="empty-state-icon">🏥</div>
                    <h3>No ODS Code Entered</h3>
                    <p>Enter an ODS code in the form to begin verification against the NHS Directory</p>
                </div>
                <%
                    }
                %>
            </div>
        </div>
        
        <!-- Footer -->
        <div class="footer">
            <p>© 2024 Hospital Identity Verification System • NHS ODS API v2.0.0</p>
            <small>
                Data sourced from NHS Spine Services • For authorized use only
            </small>
        </div>
    </div>
    
    <script>
        // Form submission loading animation
        document.getElementById('odsForm').addEventListener('submit', function() {
            const loading = document.getElementById('loading');
            const submitBtn = this.querySelector('.btn-submit');
            
            submitBtn.style.display = 'none';
            loading.classList.add('active');
        });
        
        // Auto-focus on input field
        window.onload = function() {
            const odsInput = document.getElementById('odsCode');
            if (odsInput.value === '') {
                odsInput.focus();
            }
        };
        
        // Clear form button
        function clearForm() {
            document.getElementById('odsCode').value = '';
            document.getElementById('odsCode').focus();
        }
        
        // Keyboard shortcuts
        document.addEventListener('keydown', function(e) {
            if (e.ctrlKey && e.key === 'k') {
                e.preventDefault();
                document.getElementById('odsCode').focus();
            }
            
            if (e.key === 'Escape' && document.getElementById('odsCode').value !== '') {
                clearForm();
            }
        });
    </script>
</body>
</html>