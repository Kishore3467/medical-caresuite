package com.hospital.controller;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.sql.*;
import org.json.*;

@WebServlet("/SaveSaleServlet")
public class SaveSaleServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        Connection con = null;

        System.out.println("=== SaveSaleServlet START ===");

        try {
            /* =========================
               Session validation
               ========================= */
            HttpSession session = request.getSession(false);
            if (session == null || session.getAttribute("userId") == null) {
                out.print("{\"success\":false,\"message\":\"Session expired\"}");
                return;
            }

            int userId = (Integer) session.getAttribute("userId");
            String role = (String) session.getAttribute("role");

            System.out.println("UserId = " + userId + ", Role = " + role);

            if (!"pharmacy_biller".equals(role)) {
                out.print("{\"success\":false,\"message\":\"Unauthorized\"}");
                return;
            }

            /* =========================
               Read JSON body
               ========================= */
            StringBuilder sb = new StringBuilder();
            BufferedReader reader = request.getReader();
            String line;
            while ((line = reader.readLine()) != null) {
                sb.append(line);
            }

            System.out.println("RAW JSON = " + sb);

            JSONObject data = new JSONObject(sb.toString());

            JSONArray items = data.getJSONArray("items");
            double totalAmount = data.getDouble("total");

            if (items.length() == 0) {
                out.print("{\"success\":false,\"message\":\"No items\"}");
                return;
            }

            con = com.hospital.util.DBConnection.getConnection();
            con.setAutoCommit(false);
            System.out.println("DB connected, transaction started");

            /* =========================
               Resolve pharmacy_id
               ========================= */
            PreparedStatement billerPs = con.prepareStatement(
                "SELECT pharmacy_id FROM pharmacy_biller_mapping " +
                "WHERE user_id = ? AND status = 'active'"
            );
            billerPs.setInt(1, userId);
            ResultSet billerRs = billerPs.executeQuery();

            if (!billerRs.next()) {
                out.print("{\"success\":false,\"message\":\"Biller not mapped\"}");
                con.rollback();
                return;
            }

            int pharmacyId = billerRs.getInt("pharmacy_id");
            billerRs.close();
            billerPs.close();

            System.out.println("Resolved pharmacyId = " + pharmacyId);

            /* =========================
               Resolve pharmacist_id
               ========================= */
            PreparedStatement pharmPs = con.prepareStatement(
                "SELECT id FROM pharmacists " +
                "WHERE pharmacy_id = ? AND profile_status = 'approved' " +
                "LIMIT 1"
            );
            pharmPs.setInt(1, pharmacyId);
            ResultSet pharmRs = pharmPs.executeQuery();

            if (!pharmRs.next()) {
                out.print("{\"success\":false,\"message\":\"No pharmacist available\"}");
                con.rollback();
                return;
            }

            int pharmacistId = pharmRs.getInt("id");
            pharmRs.close();
            pharmPs.close();

            System.out.println("Resolved pharmacistId = " + pharmacistId);

            /* =========================
               Insert pharmacy_bills (counter sale)
               ========================= */
            PreparedStatement billPs = con.prepareStatement(
                "INSERT INTO pharmacy_bills (prescription_id, total_amount, payment_status) " +
                "VALUES (?, ?, 'PAID')",
                Statement.RETURN_GENERATED_KEYS
            );

            billPs.setNull(1, Types.INTEGER); // counter sale
            billPs.setDouble(2, totalAmount);
            billPs.executeUpdate();

            ResultSet billRs = billPs.getGeneratedKeys();
            billRs.next();
            int billId = billRs.getInt(1);
            billRs.close();
            billPs.close();

            System.out.println("Bill created, billId = " + billId);

            /* =========================
               Insert items + safe stock update
               ========================= */
            PreparedStatement itemPs = con.prepareStatement(
                "INSERT INTO pharmacy_bill_items " +
                "(bill_id, medicine_id, quantity, price, batch_no) " +
                "VALUES (?, ?, ?, ?, ?)"
            );

            PreparedStatement stockPs = con.prepareStatement(
                "UPDATE medicine_stock " +
                "SET quantity = quantity - ? " +
                "WHERE medicine_id = ? AND batch_no = ? AND quantity >= ?"
            );

            for (int i = 0; i < items.length(); i++) {
                JSONObject item = items.getJSONObject(i);

                int qty = item.getInt("quantity");

                itemPs.setInt(1, billId);
                itemPs.setInt(2, item.getInt("medicine_id"));
                itemPs.setInt(3, qty);
                itemPs.setDouble(4, item.getDouble("price"));
                itemPs.setString(5, item.getString("batch_no"));
                itemPs.addBatch();

                stockPs.setInt(1, qty);
                stockPs.setInt(2, item.getInt("medicine_id"));
                stockPs.setString(3, item.getString("batch_no"));
                stockPs.setInt(4, qty);
                stockPs.addBatch();
            }

            itemPs.executeBatch();
            stockPs.executeBatch();
            itemPs.close();
            stockPs.close();

            System.out.println("Items inserted & stock updated");

            /* =========================
               Insert pharmacy_dispense
               ========================= */
            PreparedStatement dispPs = con.prepareStatement(
                "INSERT INTO pharmacy_dispense " +
                "(prescription_id, pharmacist_id, status) " +
                "VALUES (?, ?, 'DISPENSED')"
            );
            dispPs.setNull(1, Types.INTEGER);
            dispPs.setInt(2, pharmacistId);
            dispPs.executeUpdate();
            dispPs.close();

            con.commit();
            System.out.println("Transaction committed");

            out.print("{\"success\":true,\"bill_id\":" + billId + "}");

        } catch (Exception e) {
            try { if (con != null) con.rollback(); } catch (Exception ignored) {}
            e.printStackTrace();
            out.print("{\"success\":false,\"message\":\"Server error\"}");
        } finally {
            try { if (con != null) con.close(); } catch (Exception ignored) {}
            System.out.println("=== SaveSaleServlet END ===");
        }
    }
}
