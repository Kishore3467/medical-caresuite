<%@ page import="java.sql.*, java.io.*" %>
<%@ page trimDirectiveWhitespaces="true" %>
<%
    String documentId = request.getParameter("document_id");
    String documentType = request.getParameter("document_type");
    String filename = request.getParameter("filename");
    
    if (documentId == null || documentType == null) {
        response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Missing parameters");
        return;
    }
    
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
        
        byte[] fileData = null;
        String fileName = filename;
        String contentType = "application/octet-stream";
        
        if ("image".equals(documentType)) {
            String sql = "SELECT image_name, image_data FROM prescription_images WHERE id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(documentId));
            rs = ps.executeQuery();
            
            if (rs.next()) {
                fileName = rs.getString("image_name");
                fileData = rs.getBytes("image_data");
                
                if (fileName != null && fileName.toLowerCase().endsWith(".jpg")) {
                    contentType = "image/jpeg";
                } else if (fileName != null && fileName.toLowerCase().endsWith(".png")) {
                    contentType = "image/png";
                } else if (fileName != null && fileName.toLowerCase().endsWith(".pdf")) {
                    contentType = "application/pdf";
                }
            }
        } else if ("prescription".equals(documentType)) {
            String sql = "SELECT p.*, a.appointment_date, pt.name as patient_name, d.name as doctor_name " +
                         "FROM prescriptions p " +
                         "JOIN appointments a ON p.appointment_id = a.id " +
                         "JOIN patients pt ON a.patient_id = pt.id " +
                         "JOIN doctors d ON a.doctor_id = d.id " +
                         "WHERE p.id = ?";
            ps = conn.prepareStatement(sql);
            ps.setInt(1, Integer.parseInt(documentId));
            rs = ps.executeQuery();
            
            if (rs.next()) {
                StringBuilder content = new StringBuilder();
                content.append("MEDICAL PRESCRIPTION\n");
                content.append("===================\n\n");
                content.append("Patient Name: ").append(rs.getString("patient_name")).append("\n");
                content.append("Doctor: Dr. ").append(rs.getString("doctor_name")).append("\n");
                content.append("Appointment Date: ").append(rs.getDate("appointment_date")).append("\n\n");
                content.append("DIAGNOSIS:\n");
                content.append(rs.getString("diagnosis") != null ? rs.getString("diagnosis") : "N/A").append("\n\n");
                content.append("MEDICATIONS PRESCRIBED:\n");
                content.append(rs.getString("medications") != null ? rs.getString("medications") : "N/A").append("\n\n");
                content.append("NOTES:\n");
                content.append(rs.getString("notes") != null ? rs.getString("notes") : "N/A").append("\n\n");
                content.append("Generated on: ").append(new java.util.Date()).append("\n");
                content.append("================================");
                
                fileData = content.toString().getBytes("UTF-8");
                contentType = "text/plain";
                fileName = "Prescription_" + documentId + ".txt";
            }
        }
        
        if (fileData != null && fileData.length > 0) {
            response.reset();
            response.setContentType(contentType);
            response.setHeader("Content-Disposition", "attachment; filename=\"" + fileName + "\"");
            response.setContentLength(fileData.length);
            
            // Use the implicit 'out' is for JSP writer, but we need binary output
            // So we clear the buffer and use getOutputStream()
            out.clear();
            out = pageContext.pushBody();
            ServletOutputStream outputStream = response.getOutputStream();
            outputStream.write(fileData);
            outputStream.flush();
            outputStream.close();
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND, "File not found");
        }
        
    } catch (Exception e) {
        e.printStackTrace();
        response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Download failed: " + e.getMessage());
    } finally {
        if (rs != null) try { rs.close(); } catch (Exception e) {}
        if (ps != null) try { ps.close(); } catch (Exception e) {}
        if (conn != null) try { conn.close(); } catch (Exception e) {}
    }
%>