package com.hospital.controller;

import java.io.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.*;
import com.hospital.util.DBConnection;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    
    // Set 7 days timeout in seconds (7 * 24 * 60 * 60)
    private static final int SEVEN_DAYS_TIMEOUT_SECONDS = 7 * 24 * 60 * 60;
    
    // Method to check if hospital has active subscription
    private boolean hasActiveSubscription(Connection con, int hospitalId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM hospital_subscriptions " +
                     "WHERE hospital_id = ? AND status = 'ACTIVE' AND end_date >= CURDATE()";
        try (PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, hospitalId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1) > 0;
                }
            }
        }
        return false;
    }
    
    // Updated method to clear session and redirect to subscription issue page
    private void redirectToSubscriptionIssue(HttpServletRequest request, HttpServletResponse response, 
                                           String role, String email) throws IOException {
        
        HttpSession session = request.getSession(false);
        if (session != null) {
            // Store only necessary info for the issue page
            session.setAttribute("subscription_issue_role", role);
            session.setAttribute("subscription_issue_email", email);
            session.setAttribute("subscription_issue_time", System.currentTimeMillis());
            
            // Clear ALL other session data
            session.removeAttribute("user_id");
            session.removeAttribute("userId");
            session.removeAttribute("name");
            session.removeAttribute("role");
            session.removeAttribute("status");
            session.removeAttribute("hospital_id");
            session.removeAttribute("doctor_id");
            session.removeAttribute("lab_id");
            session.removeAttribute("pharmacist_id");
            session.removeAttribute("pharmacy_id");
            session.removeAttribute("receptionist_id");
            session.removeAttribute("rs_name");
            session.removeAttribute("hasActivePlan");
            session.removeAttribute("planCode");
            session.removeAttribute("activePlan");
            session.removeAttribute("planEndDate");
            session.removeAttribute("hospitalStatus");
            
            // Set shorter timeout for subscription issue page (5 minutes)
            session.setMaxInactiveInterval(300); // 5 minutes
        }
        
        // Redirect with parameters
        response.sendRedirect("subscription_issue.jsp?role=" + role + "&issue=inactive&email=" + 
                             java.net.URLEncoder.encode(email, "UTF-8"));
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");

        try (Connection con = DBConnection.getConnection()) {
            String sql = "SELECT * FROM users WHERE email=? AND password=?";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, password);

            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                HttpSession session = request.getSession();
                
                // *** ONLY CHANGE: Set 7 days timeout for logged-in users ***
                session.setMaxInactiveInterval(SEVEN_DAYS_TIMEOUT_SECONDS);
                
                int userId = rs.getInt("id");
                String role = rs.getString("role");

                session.setAttribute("user_id", userId);
                session.setAttribute("name", rs.getString("name"));
                session.setAttribute("role", role);
                session.setAttribute("status", rs.getString("status"));

                switch (role) {
                    case "patient":
                        response.sendRedirect("PatientDashboard.jsp");
                        break;

                    case "hospital":
                        try (Connection con2 = DBConnection.getConnection()) {
                            PreparedStatement psHosp = con2.prepareStatement(
                                "SELECT id FROM hospitals WHERE admin_id=?");
                            psHosp.setInt(1, userId);
                            ResultSet rsHosp = psHosp.executeQuery();
                            if (rsHosp.next()) {
                                int hospitalId = rsHosp.getInt("id");
                                session.setAttribute("hospital_id", hospitalId);
                                
                                // Check subscription for hospital admin
                                if (!hasActiveSubscription(con2, hospitalId)) {
                                    // For hospital role, DON'T clear session data
                                    // Instead, redirect to subscription page with hospital info intact
                                    
                                    // Store subscription needed flag
                                    session.setAttribute("subscription_needed", true);
                                    session.setAttribute("subscription_issue", "inactive");
                                    
                                    // Redirect to subscription management page
                                    response.sendRedirect("subscription_issue.jsp?role=" + role + "&issue=inactive&email=" + 
                                            java.net.URLEncoder.encode(email, "UTF-8"));
                                    return;
                                }
                            }
                        }
                        response.sendRedirect("HospitalDashboard.jsp");
                        break;
                        
                    case "laboratory":
                        try (Connection con2 = DBConnection.getConnection()) {
                            PreparedStatement psLab = con2.prepareStatement(
                                "SELECT hospital_id, lab_id FROM lab_staff WHERE user_id = ? AND status = 'active'"
                            );
                            psLab.setInt(1, userId);
                            ResultSet rsLab = psLab.executeQuery();

                            if (rsLab.next()) {
                                int hospitalId = rsLab.getInt("hospital_id");
                                session.setAttribute("hospital_id", hospitalId);
                                session.setAttribute("lab_id", rsLab.getInt("lab_id"));
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(con2, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            } else {
                                response.sendRedirect("login.jsp?error=lab_not_assigned");
                                return;
                            }
                        }
                        response.sendRedirect("lab_dashboard.jsp");
                        break;
                        
                    case "pharmacist":
                        try (Connection con5 = DBConnection.getConnection()) {
                            System.out.println(userId);
                            PreparedStatement psPharma = con5.prepareStatement(
                                "SELECT id, hospital_id, pharmacy_id FROM pharmacists WHERE user_id=?"
                            );
                            psPharma.setInt(1, userId);
                            ResultSet rsPharma = psPharma.executeQuery();

                            if (rsPharma.next()) {
                                int hospitalId = rsPharma.getInt("hospital_id");
                                session.setAttribute("pharmacist_id", rsPharma.getInt("id"));
                                session.setAttribute("hospital_id", hospitalId);
                                session.setAttribute("pharmacy_id", rsPharma.getInt("pharmacy_id"));
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(con5, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            } else {
                                response.sendRedirect("login.jsp?error=pharmacist_not_approved");
                                return;
                            }
                        }
                        response.sendRedirect("pharmacy_dashboard.jsp");
                        break;
                        
                    case "pharmacy_biller":
                        try (Connection con6 = DBConnection.getConnection()) {
                            PreparedStatement psBiller = con6.prepareStatement(
                                "SELECT id, hospital_id, pharmacy_id " +
                                "FROM pharmacy_biller_mapping " +
                                "WHERE user_id = ? AND status = 'active'"
                            );
                            psBiller.setInt(1, userId);
                            ResultSet rsBiller = psBiller.executeQuery();

                            if (rsBiller.next()) {
                                int hospitalId = rsBiller.getInt("hospital_id");
                                session.setAttribute("userId", userId);
                                session.setAttribute("hospitalId", hospitalId);
                                session.setAttribute("hospital_id", hospitalId);
                                session.setAttribute("pharmacyId", rsBiller.getInt("pharmacy_id"));
                                session.setAttribute("pharmacy_id", rsBiller.getInt("pharmacy_id"));
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(con6, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            } else {
                                response.sendRedirect("login.jsp?error=pharmacy_biller_not_assigned");
                                return;
                            }
                        }
                        response.sendRedirect("pharmacy_billing.jsp");
                        break;

                    case "doctor":
                        try (Connection con3 = DBConnection.getConnection()) {
                            PreparedStatement psDoc = con3.prepareStatement(
                                "SELECT id, hospital_id FROM doctors WHERE user_id=?"
                            );
                            psDoc.setInt(1, userId);
                            ResultSet rsDoc = psDoc.executeQuery();
                            if (rsDoc.next()) {
                                int hospitalId = rsDoc.getInt("hospital_id");
                                session.setAttribute("doctor_id", rsDoc.getInt("id"));
                                session.setAttribute("hospital_id", hospitalId);
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(con3, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            }
                        }
                        response.sendRedirect("doctors.jsp");
                        break;

                    case "nurse":
                        try (Connection conNurse = DBConnection.getConnection()) {
                            PreparedStatement psNurse = conNurse.prepareStatement(
                                "SELECT hospital_id FROM nurses WHERE user_id=?"
                            );
                            psNurse.setInt(1, userId);
                            ResultSet rsNurse = psNurse.executeQuery();
                            if (rsNurse.next()) {
                                int hospitalId = rsNurse.getInt("hospital_id");
                                session.setAttribute("hospital_id", hospitalId);
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(conNurse, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            }
                        }
                        response.sendRedirect("nurse.jsp");
                        break;

                    case "receptionist":
                        try (Connection con4 = DBConnection.getConnection()) {
                            PreparedStatement psRec = con4.prepareStatement(
                                "SELECT id, name, hospital_id FROM receptionists WHERE user_id=?"
                            );
                            psRec.setInt(1, userId);
                            ResultSet rsRec = psRec.executeQuery();
                            if (rsRec.next()) {
                                int hospitalId = rsRec.getInt("hospital_id");
                                session.setAttribute("rs_name", rsRec.getString("name"));
                                session.setAttribute("receptionist_id", rsRec.getInt("id"));
                                session.setAttribute("hospital_id", hospitalId);
                                
                                // Check if hospital has active subscription
                                if (!hasActiveSubscription(con4, hospitalId)) {
                                    redirectToSubscriptionIssue(request, response, role, email);
                                    return;
                                }
                            }
                        }
                        response.sendRedirect("receptionist_dashboard.jsp");
                        break;

                    case "admin":
                        // Admin doesn't need subscription check
                        response.sendRedirect("caresuite_admin.jsp");
                        break;

                    default:
                        response.sendRedirect("login.jsp?error=Invalid role");
                        break;
                }
            } else {
                response.sendRedirect("login.jsp?error=Invalid email or password");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("login.jsp?error=Server error");
        }
    }
}