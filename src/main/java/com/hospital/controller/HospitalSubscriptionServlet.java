package com.hospital.controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.Timestamp;
import java.time.LocalDateTime;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.hospital.util.DBConnection;

@WebServlet("/subscribe")
public class HospitalSubscriptionServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json");
        PrintWriter out = response.getWriter();

        System.out.println("===== SUBSCRIPTION REQUEST START =====");

        /* -------------------- SESSION VALIDATION -------------------- */
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"error\":\"Session expired\"}");
            return;
        }

        Integer adminUserId = (Integer) session.getAttribute("user_id");
        Integer hospitalId  = (Integer) session.getAttribute("hospital_id");
        
        System.out.println("adminUserId"+adminUserId);
        System.out.println("hospitalId"+hospitalId);
        if (adminUserId == null || hospitalId == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            out.write("{\"error\":\"Unauthorized user\"}");
            return;
        }

        /* -------------------- REQUEST PARAMS -------------------- */
        String paypalSubscriptionId = request.getParameter("subscription_id");
        String planCode = request.getParameter("plan");
        String planName = request.getParameter("plan_name");

        if (paypalSubscriptionId == null || planCode == null || planName == null) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            out.write("{\"error\":\"Missing parameters\"}");
            return;
        }

        /* -------------------- PLAN MAPPING -------------------- */
        String paypalPlanId;
        int durationDays;
        double price;

        switch (planCode.toLowerCase()) {
            case "flex":
                paypalPlanId = "P-6C960684SA109102BNGL6Y7Y";
                durationDays = 30;
                price = 9.99;
                break;

            case "clinical":
                paypalPlanId = "P-11U25630T2337924HNGL62MA";
                durationDays = 90;
                price = 24.99;
                break;

            case "infinite":
                paypalPlanId = "P-27G93228NC079305JNGL63BY";
                durationDays = 365;
                price = 79.99;
                break;

            default:
                response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                out.write("{\"error\":\"Invalid plan\"}");
                return;
        }

        LocalDateTime startDate = LocalDateTime.now();
        LocalDateTime endDate   = startDate.plusDays(durationDays);

        /* -------------------- DATABASE TRANSACTION -------------------- */
        try (Connection conn = DBConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {
                // 1️⃣ Expire existing active subscriptions
                String expireSql =
                        "UPDATE hospital_subscriptions " +
                        "SET status='EXPIRED' " +
                        "WHERE hospital_id=? AND status='ACTIVE'";

                try (PreparedStatement ps = conn.prepareStatement(expireSql)) {
                    ps.setInt(1, hospitalId);
                    ps.executeUpdate();
                }

                // 2️⃣ Insert new subscription
                String insertSql =
                        "INSERT INTO hospital_subscriptions " +
                        "(hospital_id, admin_user_id, paypal_subscription_id, paypal_plan_id, " +
                        "plan_code, plan_name, plan_duration_days, price, currency, " +
                        "start_date, end_date, status) " +
                        "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'GBP', ?, ?, 'ACTIVE')";

                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setInt(1, hospitalId);
                    ps.setInt(2, adminUserId);
                    ps.setString(3, paypalSubscriptionId);
                    ps.setString(4, paypalPlanId);
                    ps.setString(5, planCode.toUpperCase());
                    ps.setString(6, planName);
                    ps.setInt(7, durationDays);
                    ps.setDouble(8, price);
                    ps.setTimestamp(9, Timestamp.valueOf(startDate));
                    ps.setTimestamp(10, Timestamp.valueOf(endDate));
                    ps.executeUpdate();
                }

                conn.commit();

                /* -------------------- SESSION UPDATE -------------------- */
                session.setAttribute("activePlan", planName);
                session.setAttribute("planCode", planCode.toUpperCase());
                session.setAttribute("planEndDate", endDate);

                /* -------------------- JSON RESPONSE -------------------- */
                out.write(
                    "{"
                    + "\"status\":\"success\","
                    + "\"planName\":\"" + planName + "\","
                    + "\"subscriptionId\":\"" + paypalSubscriptionId + "\","
                    + "\"startDate\":\"" + startDate.toLocalDate() + "\","
                    + "\"endDate\":\"" + endDate.toLocalDate() + "\""
                    + "}"
                );

                System.out.println("===== SUBSCRIPTION SUCCESS =====");

            } catch (Exception e) {
                conn.rollback();
                e.printStackTrace();
                response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                out.write("{\"error\":\"Database error\"}");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            out.write("{\"error\":\"Connection error\"}");
        }
    }
}