package com.hospital.controller;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import java.util.*;
import java.util.Properties;
import jakarta.mail.*;
import jakarta.mail.internet.*;
import org.json.*;

@WebServlet("/PharmacyBillingServlet")
public class PharmacyBillingServlet extends HttpServlet {
    
    // Email configuration
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String EMAIL_USERNAME = "devopstrioglobal@gmail.com";
    private static final String EMAIL_PASSWORD = "mdki ibrw zbas essn";
    
    private Session mailSession;
    
    @Override
    public void init() throws ServletException {
        super.init();
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);
        
        mailSession = Session.getInstance(props, new jakarta.mail.Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(EMAIL_USERNAME, EMAIL_PASSWORD);
            }
        });
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        Connection con = null;
        
        // Variables for email data
        Map<String, Object> emailData = new HashMap<>();
        List<Map<String, Object>> medicineItems = new ArrayList<>();

        try {
            StringBuilder jsonBuffer = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                jsonBuffer.append(line);
            }

            JSONObject billData = new JSONObject(jsonBuffer.toString());

            int prescriptionId = billData.getInt("prescription_id");
            double totalAmount = billData.getDouble("total");
            JSONArray items = billData.getJSONArray("items");

            if (prescriptionId <= 0 || items.length() == 0) {
                out.print("{\"status\":\"error\",\"message\":\"Invalid billing data\"}");
                return;
            }

            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                out.print("{\"status\":\"error\",\"message\":\"Session expired\"}");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");

            con = com.hospital.util.DBConnection.getConnection();
            con.setAutoCommit(false);

            PreparedStatement billerPs = con.prepareStatement(
                "SELECT pharmacy_id FROM pharmacy_biller_mapping WHERE user_id = ?"
            );
            billerPs.setInt(1, userId);
            ResultSet billerRs = billerPs.executeQuery();

            if (!billerRs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"Pharmacy biller not mapped\"}");
                con.rollback();
                return;
            }

            int pharmacyId = billerRs.getInt("pharmacy_id");
            billerRs.close();
            billerPs.close();

            PreparedStatement pharmPs = con.prepareStatement(
                "SELECT id FROM pharmacists WHERE pharmacy_id = ? LIMIT 1"
            );
            pharmPs.setInt(1, pharmacyId);
            ResultSet pharmRs = pharmPs.executeQuery();

            if (!pharmRs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"No approved pharmacist found\"}");
                con.rollback();
                return;
            }

            int pharmacistId = pharmRs.getInt("id");
            pharmRs.close();
            pharmPs.close();

            PreparedStatement pharmacyPs = con.prepareStatement(
                "SELECT p.name, p.location FROM pharmacies p WHERE p.id = ?"
            );
            pharmacyPs.setInt(1, pharmacyId);
            ResultSet pharmacyRs = pharmacyPs.executeQuery();
            
            if (pharmacyRs.next()) {
                emailData.put("pharmacyName", pharmacyRs.getString("name"));
                emailData.put("pharmacyAddress", pharmacyRs.getString("location"));
            }
            pharmacyRs.close();
            pharmacyPs.close();

            PreparedStatement patientPs = con.prepareStatement(
                "SELECT u.email, u.name AS patient_name, pr.age, " +
                "d.name AS doctor_name, d.specialization, " +
                "h.name AS hospital_name " +
                "FROM prescriptions pr " +
                "JOIN patients pa ON pr.patient_id = pa.id " +
                "JOIN users u ON pa.user_id = u.id " +
                "JOIN doctors d ON pr.doctor_id = d.id " +
                "JOIN hospitals h ON pr.hospital_id = h.id " +
                "WHERE pr.id = ?"
            );
            patientPs.setInt(1, prescriptionId);
            ResultSet patientRs = patientPs.executeQuery();
            
            if (patientRs.next()) {
                emailData.put("patientEmail", patientRs.getString("email"));
                emailData.put("patientName", patientRs.getString("patient_name"));
                emailData.put("age", patientRs.getString("age"));
                emailData.put("doctorName", patientRs.getString("doctor_name"));
                emailData.put("specialization", patientRs.getString("specialization"));
                emailData.put("hospitalName", patientRs.getString("hospital_name"));
            }
            patientRs.close();
            patientPs.close();

            PreparedStatement chk = con.prepareStatement(
                "SELECT bill_id FROM pharmacy_bills WHERE prescription_id = ?"
            );
            chk.setInt(1, prescriptionId);
            ResultSet chkRs = chk.executeQuery();

            if (chkRs.next()) {
                out.print("{\"status\":\"error\",\"message\":\"Already billed\"}");
                con.rollback();
                return;
            }
            chkRs.close();
            chk.close();

            PreparedStatement billPs = con.prepareStatement(
                "INSERT INTO pharmacy_bills (pharmacy_id, prescription_id, total_amount, payment_status) " +
                "VALUES (?, ?, ?, 'PAID')",
                Statement.RETURN_GENERATED_KEYS
            );
            billPs.setInt(1, pharmacyId);
            billPs.setInt(2, prescriptionId);
            billPs.setDouble(3, totalAmount);
            billPs.executeUpdate();

            ResultSet billRs = billPs.getGeneratedKeys();
            billRs.next();
            int billId = billRs.getInt(1);
            billRs.close();
            billPs.close();
            
            emailData.put("billId", "BILL-" + String.format("%06d", billId));
            emailData.put("totalAmount", totalAmount);
            emailData.put("billDate", new java.sql.Date(System.currentTimeMillis()));

            PreparedStatement itemPs = con.prepareStatement(
                "INSERT INTO pharmacy_bill_items (bill_id, medicine_id, quantity, price, batch_no) " +
                "VALUES (?, ?, ?, ?, ?)"
            );

            PreparedStatement stockPs = con.prepareStatement(
                "UPDATE medicine_stock SET quantity = quantity - ? WHERE medicine_id = ? AND batch_no = ?"
            );

            PreparedStatement medicinePs = con.prepareStatement(
                "SELECT m.medicine_name AS name, m.manufacturer, m.category AS type FROM medicines m WHERE m.medicine_id = ?"
            );

            for (int i = 0; i < items.length(); i++) {
                JSONObject item = items.getJSONObject(i);

                int medicineId = item.getInt("medicine_id");
                int qty = item.getInt("quantity");
                double price = item.getDouble("price");
                String batchNo = item.getString("batch_no");

                itemPs.setInt(1, billId);
                itemPs.setInt(2, medicineId);
                itemPs.setInt(3, qty);
                itemPs.setDouble(4, price);
                itemPs.setString(5, batchNo);
                itemPs.addBatch();

                stockPs.setInt(1, qty);
                stockPs.setInt(2, medicineId);
                stockPs.setString(3, batchNo);
                stockPs.addBatch();

                medicinePs.setInt(1, medicineId);
                ResultSet medicineRs = medicinePs.executeQuery();
                if (medicineRs.next()) {
                    Map<String, Object> medicineItem = new HashMap<>();
                    medicineItem.put("name", medicineRs.getString("name"));
                    medicineItem.put("manufacturer", medicineRs.getString("manufacturer"));
                    medicineItem.put("type", medicineRs.getString("type"));
                    medicineItem.put("quantity", qty);
                    medicineItem.put("price", price);
                    medicineItem.put("batchNo", batchNo);
                    medicineItem.put("subtotal", qty * price);
                    medicineItems.add(medicineItem);
                }
                medicineRs.close();
            }

            itemPs.executeBatch();
            stockPs.executeBatch();
            itemPs.close();
            stockPs.close();
            medicinePs.close();

            PreparedStatement dispPs = con.prepareStatement(
                "INSERT INTO pharmacy_dispense (prescription_id, pharmacist_id, status) VALUES (?, ?, 'DISPENSED')"
            );
            dispPs.setInt(1, prescriptionId);
            dispPs.setInt(2, pharmacistId);
            dispPs.executeUpdate();
            dispPs.close();

            emailData.put("medicineItems", medicineItems);

            con.commit();

            if (emailData.get("patientEmail") != null) {
                sendPharmacyBillEmail(emailData);
            }

            out.print("{\"status\":\"success\",\"bill_id\":" + billId + ",\"message\":\"Bill processed and email sent\"}");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            out.print("{\"status\":\"error\",\"message\":\"Billing failed: " + e.getMessage() + "\"}");
        } finally {
            try { if (con != null) con.close(); } catch (Exception ignored) {}
        }
    }
    
    private void sendPharmacyBillEmail(Map<String, Object> emailData) {
        new Thread(() -> {
            try {
                String patientEmail = (String) emailData.get("patientEmail");
                String patientName = (String) emailData.get("patientName");
                String billId = (String) emailData.get("billId");
                double totalAmount = (Double) emailData.get("totalAmount");
                String pharmacyName = (String) emailData.get("pharmacyName");
                String pharmacyAddress = (String) emailData.get("pharmacyAddress");
                String doctorName = (String) emailData.get("doctorName");
                
                @SuppressWarnings("unchecked")
                List<Map<String, Object>> medicineItems = (List<Map<String, Object>>) emailData.get("medicineItems");

                Message message = new MimeMessage(mailSession);
                message.setFrom(new InternetAddress(EMAIL_USERNAME, "CareSuite Pharmacy"));
                message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(patientEmail));
                message.setSubject("Pharmacy Bill - " + billId + " - " + pharmacyName);
                
                String htmlContent = createPharmacyBillEmailTemplate(
                    patientName, billId, totalAmount, pharmacyName, pharmacyAddress,
                    doctorName, medicineItems, emailData
                );
                
                message.setContent(htmlContent, "text/html; charset=utf-8");
                Transport.send(message);
                
                System.out.println("✅ Pharmacy bill email sent to: " + patientEmail);
                
            } catch (Exception e) {
                System.err.println("❌ Failed to send pharmacy bill email: " + e.getMessage());
            }
        }).start();
    }
    
    private String createPharmacyBillEmailTemplate(String patientName, String billId, 
                                                   double totalAmount, String pharmacyName,
                                                   String pharmacyAddress, String doctorName,
                                                   List<Map<String, Object>> medicineItems,
                                                   Map<String, Object> emailData) {
        
        StringBuilder itemsTable = new StringBuilder();
        double subtotal = 0;
        
        for (Map<String, Object> item : medicineItems) {
            String name = (String) item.get("name");
            String manufacturer = (String) item.get("manufacturer");
            String type = (String) item.get("type");
            int quantity = (Integer) item.get("quantity");
            double price = ((Number) item.get("price")).doubleValue();
            String batchNo = (String) item.get("batchNo");
            double itemTotal = quantity * price;
            subtotal += itemTotal;
            
            itemsTable.append("<tr style=\"border-bottom: 1px solid #f0f0f0;\">")
                     .append("<td style=\"padding: 12px 8px;\">")
                     .append("<div style=\"font-weight: 600; color: #111;\">").append(escapeHtml(name)).append("</div>")
                     .append("<div style=\"font-size: 12px; color: #666;\">")
                     .append(escapeHtml(manufacturer)).append(" | ").append(escapeHtml(type)).append(" | Batch: ").append(escapeHtml(batchNo))
                     .append("</div></td>")
                     .append("<td style=\"padding: 12px 8px; text-align: center;\">").append(quantity).append("</td>")
                     .append("<td style=\"padding: 12px 8px; text-align: right;\">₹").append(String.format("%.2f", price)).append("</td>")
                     .append("<td style=\"padding: 12px 8px; text-align: right; font-weight: 600;\">₹").append(String.format("%.2f", itemTotal)).append("</td>")
                     .append("</tr>");
        }
        
        double gst = subtotal * 0.05;
        double grandTotal = subtotal + gst;
        
        return "<!DOCTYPE html>" +
               "<html lang=\"en\">" +
               "<head>" +
               "    <meta charset=\"UTF-8\">" +
               "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">" +
               "    <title>Pharmacy Bill - " + billId + " - CareSuite</title>" +
               "    <style>" +
               "        * { margin: 0; padding: 0; box-sizing: border-box; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif; }" +
               "        body { background-color: #ffffff; color: #111111; }" +
               "        .email-container { max-width: 650px; margin: 0 auto; background: #ffffff; }" +
               "        .logo-section { padding: 20px 25px; display: flex; align-items: center; gap: 12px; }" +
               "        .logo-section img { max-height: 40px; }" +
               "        .logo-text { font-size: 20px; font-weight: 700; color: #2e7d32; letter-spacing: -0.5px; }" +
               "        .banner-section img { width: 100%; height: auto; display: block; border: none; }" +
               "        .content { padding: 35px 25px; }" +
               "        .greeting { font-size: 16px; color: #111111; margin-bottom: 20px; }" +
               "        .message { font-size: 16px; color: #111111; margin-bottom: 35px; line-height: 1.6; }" +
               "        .action-box { border: 1px solid #e0e0e0; border-radius: 12px; padding: 35px 20px; margin-bottom: 40px; text-align: center; }" +
               "        .action-title { font-size: 12px; text-transform: uppercase; color: #111111; margin-bottom: 25px; letter-spacing: 0.5px; }" +
               "        .status-blocks { display: flex; justify-content: center; gap: 10px; margin-bottom: 20px; flex-wrap: wrap; }" +
               "        .status-char { border: 1px solid #2e7d32; padding: 10px 15px; font-size: 24px; color: #2e7d32; border-radius: 2px; text-transform: uppercase; }" +
               "        .action-subtext { font-size: 11px; color: #111111; }" +
               "        .action-subtext span { color: #2e7d32; font-weight: 600; }" +
               "        .bill-details { border: 1px solid #e0e0e0; border-radius: 12px; padding: 25px; margin-bottom: 30px; }" +
               "        .detail-row { display: flex; padding: 12px 0; border-bottom: 1px solid #f0f0f0; }" +
               "        .detail-label { width: 140px; font-weight: 600; color: #111111; font-size: 14px; }" +
               "        .detail-value { flex: 1; color: #333333; font-size: 14px; }" +
               "        .medicines-table { width: 100%; border-collapse: collapse; margin: 20px 0; }" +
               "        .medicines-table th { text-align: left; padding: 12px 8px; background: #e8f5e9; color: #2e7d32; font-size: 13px; }" +
               "        .medicines-table td { padding: 12px 8px; border-bottom: 1px solid #f0f0f0; }" +
               "        .total-section { background: #f8f9ff; border-radius: 12px; padding: 20px; margin: 20px 0; }" +
               "        .total-row { display: flex; justify-content: space-between; padding: 10px 0; }" +
               "        .grand-total { border-top: 2px solid #2e7d32; margin-top: 10px; padding-top: 15px; font-size: 18px; }" +
               "        .warning-box { border: 1px solid #e0e0e0; border-radius: 4px; padding: 20px 25px; display: flex; align-items: center; margin-bottom: 30px; }" +
               "        .warning-icon { margin-right: 20px; }" +
               "        .warning-text { font-size: 11px; color: #111111; line-height: 1.5; }" +
               "        .footer { padding: 40px 25px 30px; text-align: center; border-top: 1px solid #f0f0f0; }" +
               "        .footer-links { margin-bottom: 12px; }" +
               "        .footer-links a { color: #111111; text-decoration: none; font-size: 12px; margin: 0 8px; border-bottom: 1px solid #666666; padding-bottom: 1px; }" +
               "        .social-icons { margin: 25px 0; }" +
               "        .social-icons a { display: inline-block; margin: 0 8px; text-decoration: none; }" +
               "        .social-icon { width: 28px; height: 28px; vertical-align: middle; }" +
               "        .copyright { color: #111111; font-size: 11px; line-height: 1.6; margin-bottom: 20px; }" +
               "        .bottom-bar { background-color: #388e3c; color: white; text-align: center; padding: 12px; font-size: 10px; font-weight: 600; }" +
               "        @media (max-width: 600px) { .status-char { padding: 5px 10px; font-size: 18px; } .detail-label { width: 100px; font-size: 12px; } .detail-value { font-size: 12px; } }" +
               "    </style>" +
               "</head>" +
               "<body>" +
               "    <div class=\"email-container\">" +
               "        <div class=\"logo-section\">" +
               "            <img src=\"https://caresuite.devopstrio.co.uk/uploads/caresuite_logo.png\" alt=\"CareSuite\">" +
               "            <span class=\"logo-text\">CareSuite</span>" +
               "        </div>" +
               "        <div class=\"banner-section\">" +
               "            <img src=\"https://caresuite.devopstrio.co.uk/uploads/banner.png\" alt=\"CareSuite Banner\">" +
               "        </div>" +
               "        <div class=\"content\">" +
               "            <div class=\"greeting\">Hello " + escapeHtml(patientName) + ",</div>" +
               "            <div class=\"message\">" +
               "                Your medicines have been dispensed successfully. Please find your pharmacy bill below." +
               "            </div>" +
               "            <div class=\"action-box\">" +
               "                <div class=\"action-title\">PAYMENT STATUS</div>" +
               "                <div class=\"status-blocks\">" +
               "                    <div class=\"status-char\">P</div><div class=\"status-char\">A</div><div class=\"status-char\">I</div><div class=\"status-char\">D</div>" +
               "                </div>" +
               "                <div class=\"action-subtext\">Payment <span>Successful</span></div>" +
               "            </div>" +
               "            <div class=\"bill-details\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">📄 Bill Details</h3>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Bill ID:</div><div class=\"detail-value\"><strong>" + escapeHtml(billId) + "</strong></div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Pharmacy:</div><div class=\"detail-value\">" + escapeHtml(pharmacyName) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Address:</div><div class=\"detail-value\">" + escapeHtml(pharmacyAddress) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Prescribed by:</div><div class=\"detail-value\">Dr. " + escapeHtml(doctorName) + "</div></div>" +
               "                <div class=\"detail-row\"><div class=\"detail-label\">Date:</div><div class=\"detail-value\">" + new java.text.SimpleDateFormat("dd MMM yyyy, hh:mm a").format(new java.util.Date()) + "</div></div>" +
               "            </div>" +
               "            <div class=\"medicines-section\">" +
               "                <h3 style=\"color: #2e7d32; margin-bottom: 15px;\">💊 Medicines Dispensed</h3>" +
               "                <table class=\"medicines-table\">" +
               "                    <thead><tr><th>Medicine</th><th>Qty</th><th>Price</th><th>Total</th></tr></thead>" +
               "                    <tbody>" + itemsTable.toString() + "</tbody>" +
               "                </table>" +
               "            </div>" +
               "            <div class=\"total-section\">" +
               "                <div class=\"total-row\"><span>Subtotal:</span><span>₹" + String.format("%.2f", subtotal) + "</span></div>" +
               "                <div class=\"total-row\"><span>GST (5%):</span><span>₹" + String.format("%.2f", gst) + "</span></div>" +
               "                <div class=\"total-row grand-total\"><span style=\"font-weight: 700;\">Grand Total:</span><span style=\"font-weight: 700; color: #2e7d32; font-size: 18px;\">₹" + String.format("%.2f", grandTotal) + "</span></div>" +
               "            </div>" +
               "            <div class=\"warning-box\">" +
               "                <div class=\"warning-icon\"><img src=\"https://img.icons8.com/color/48/000000/error--v1.png\" alt=\"Warning\" width=\"30\"></div>" +
               "                <div class=\"warning-text\">" +
               "                    💊 Important: Take medicines as prescribed by your doctor. Keep this bill for future reference.<br>" +
               "                    Store medicines in a cool, dry place. Check expiry date before consumption." +
               "                </div>" +
               "            </div>" +
               "        </div>" +
               "        <div class=\"footer\">" +
               "            <div class=\"footer-links\"><a href=\"#\">Privacy Policy</a><a href=\"#\">Terms of Service</a><a href=\"#\">Cookie Policy</a></div>" +
               "            <div class=\"footer-links\" style=\"margin-top: 10px;\"><a href=\"#\">GDPR Compliance</a><a href=\"#\">Disclaimer</a></div>" +
               "            <div class=\"social-icons\">" +
               "                <a href=\"https://linkedin.com/company/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/linkedin.png\" alt=\"LinkedIn\" class=\"social-icon\"></a>" +
               "                <a href=\"https://facebook.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/facebook-new.png\" alt=\"Facebook\" class=\"social-icon\"></a>" +
               "                <a href=\"https://instagram.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/fluency/48/instagram-new.png\" alt=\"Instagram\" class=\"social-icon\"></a>" +
               "                <a href=\"https://youtube.com/caresuite\" target=\"_blank\"><img src=\"https://img.icons8.com/color/48/youtube-play.png\" alt=\"YouTube\" class=\"social-icon\"></a>" +
               "            </div>" +
               "            <div class=\"copyright\">Copyright 2026 Devopstrio Ltd. All rights reserved.<br>We are located at 128, City Road, London, EC1V 2NX<br>United Kingdom</div>" +
               "        </div>" +
               "        <div class=\"bottom-bar\">© 2026 Devopstrio. All rights reserved.</div>" +
               "    </div>" +
               "</body>" +
               "</html>";
    }
    
    private String escapeHtml(String text) {
        if (text == null) return "";
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;")
                   .replace("'", "&#39;");
    }
}