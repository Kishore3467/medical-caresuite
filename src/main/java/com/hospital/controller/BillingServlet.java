package com.hospital.controller;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.*;
import java.sql.*;
import org.json.*;

import com.hospital.util.DBConnection;

@WebServlet("/pharmacy/billing")
public class BillingServlet extends HttpServlet {

    // ===================== SEARCH MEDICINE =====================
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        res.setContentType("application/json");
        res.setCharacterEncoding("UTF-8");

        String action = req.getParameter("action");

        if ("search_medicine".equals(action)) {
            searchMedicine(req, res);
        }
    }

    private void searchMedicine(HttpServletRequest req, HttpServletResponse res)
            throws IOException {

        JSONArray medicines = new JSONArray();
        String term = req.getParameter("term");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                "SELECT m.medicine_id, m.medicine_name, m.price, " +
                "COALESCE(s.quantity,0) AS stock " +
                "FROM medicines m " +
                "LEFT JOIN medicine_stock s ON m.medicine_id = s.medicine_id " +
                "WHERE m.medicine_name LIKE ? AND m.status='ACTIVE' " +
                "LIMIT 10")) {

            ps.setString(1, "%" + term + "%");
            ResultSet rs = ps.executeQuery();

            while (rs.next()) {
                JSONObject m = new JSONObject();
                m.put("id", rs.getInt("medicine_id"));
                m.put("name", rs.getString("medicine_name"));
                m.put("price", rs.getDouble("price"));
                m.put("stock", rs.getInt("stock"));
                medicines.put(m);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }

        JSONObject result = new JSONObject();
        result.put("medicines", medicines);
        res.getWriter().write(result.toString());
    }

    // ===================== GENERATE BILL =====================
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        res.setContentType("application/json");
        res.setCharacterEncoding("UTF-8");

        Connection con = null;
        JSONObject responseJson = new JSONObject();

        try {
            JSONArray items = new JSONArray(req.getReader().readLine());
            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            double total = 0;

            for (int i = 0; i < items.length(); i++) {
                JSONObject o = items.getJSONObject(i);

                int medicineId = o.getInt("id");
                int qty = o.getInt("qty");
                double price = o.getDouble("price");

                total += qty * price;

                // Check stock
                PreparedStatement check = con.prepareStatement(
                    "SELECT quantity FROM medicine_stock WHERE medicine_id=?");
                check.setInt(1, medicineId);
                ResultSet rs = check.executeQuery();

                if (!rs.next() || rs.getInt(1) < qty) {
                    con.rollback();
                    responseJson.put("error", "Insufficient stock");
                    res.getWriter().write(responseJson.toString());
                    return;
                }

                // Update stock
                PreparedStatement update = con.prepareStatement(
                    "UPDATE medicine_stock SET quantity = quantity - ? WHERE medicine_id=?");
                update.setInt(1, qty);
                update.setInt(2, medicineId);
                update.executeUpdate();
            }

            // Insert bill
            PreparedStatement bill = con.prepareStatement(
                "INSERT INTO pharmacy_bills (total_amount, payment_mode) VALUES (?,?)",
                Statement.RETURN_GENERATED_KEYS);
            bill.setDouble(1, total);
            bill.setString(2, "CASH");
            bill.executeUpdate();

            ResultSet keys = bill.getGeneratedKeys();
            keys.next();
            int billId = keys.getInt(1);

            con.commit();

            responseJson.put("success", true);
            responseJson.put("bill_number", "CS" + billId);
            responseJson.put("total", total);

        } catch (Exception e) {
            e.printStackTrace();
            try { if (con != null) con.rollback(); } catch (Exception ex) {}
            responseJson.put("error", "Billing failed");
        } finally {
            try { if (con != null) con.close(); } catch (Exception ex) {}
        }

        res.getWriter().write(responseJson.toString());
    }
}
