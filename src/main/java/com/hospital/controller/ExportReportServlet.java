package com.hospital.controller;

import java.io.*;
import java.sql.*;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.Date;

import javax.servlet.*;
import javax.servlet.http.*;

import com.hospital.util.DBConnection;

public class ExportReportServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String role = (String) session.getAttribute("role");

        if (role == null || !"admin".equals(role)) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        String reportType = request.getParameter("reportType");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String status = request.getParameter("status");
        String format = request.getParameter("format");

        if ("preview".equals(action)) {
            response.sendRedirect("caresuite_reports.jsp?action=preview&reportType=" + reportType);
            return;
        }

        if ("export".equals(action)) {
            try {
                if ("pdf".equals(format)) exportPDF(reportType, startDate, endDate, status, response);
                else if ("excel".equals(format)) exportExcel(reportType, startDate, endDate, status, response);
                else if ("csv".equals(format)) exportCSV(reportType, startDate, endDate, status, response);
            } catch (Exception e) {
                e.printStackTrace();
                response.sendRedirect("ExportReport.jsp?error=export_failed");
            }
        }
    }

    /* ========================= EXPORT HANDLERS ========================= */

    private void exportPDF(String reportType, String startDate, String endDate,
                           String status, HttpServletResponse response) throws Exception {

        response.setContentType("application/pdf");
        response.setHeader("Content-Disposition", "attachment; filename=report_" + reportType + ".pdf");

        PrintWriter out = response.getWriter();
        writeHTMLHeader(out, reportType);
        writeReportData(out, reportType, startDate, endDate, status);
        writeHTMLFooter(out);
    }

    private void exportExcel(String reportType, String startDate, String endDate,
                             String status, HttpServletResponse response) throws Exception {

        response.setContentType("application/vnd.ms-excel");
        response.setHeader("Content-Disposition", "attachment; filename=report_" + reportType + ".xls");

        PrintWriter out = response.getWriter();
        writeHTMLHeader(out, reportType);
        writeReportData(out, reportType, startDate, endDate, status);
        writeHTMLFooter(out);
    }

    private void exportCSV(String reportType, String startDate, String endDate,
                           String status, HttpServletResponse response) throws Exception {

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=report_" + reportType + ".csv");

        PrintWriter out = response.getWriter();
        String[] headers = getColumnHeaders(reportType);
        out.println(String.join(",", headers));

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = prepareStatement(con, reportType, startDate, endDate, status);
             ResultSet rs = ps.executeQuery()) {

            int cols = rs.getMetaData().getColumnCount();
            while (rs.next()) {
                List<String> row = new ArrayList<>();
                for (int i = 1; i <= cols; i++) {
                    row.add(rs.getString(i) == null ? "" : rs.getString(i));
                }
                out.println(String.join(",", row));
            }
        }
    }

    /* ========================= CORE DATA ========================= */

    private void writeReportData(PrintWriter out, String reportType,
                                 String startDate, String endDate, String status) throws Exception {

        out.println("<table border='1'>");
        out.println("<tr>");

        for (String header : getColumnHeaders(reportType)) {
            out.println("<th>" + header + "</th>");
        }
        out.println("</tr>");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = prepareStatement(con, reportType, startDate, endDate, status);
             ResultSet rs = ps.executeQuery()) {

            int cols = rs.getMetaData().getColumnCount();
            while (rs.next()) {
                out.println("<tr>");
                for (int i = 1; i <= cols; i++) {
                    out.println("<td>" + (rs.getString(i) == null ? "" : rs.getString(i)) + "</td>");
                }
                out.println("</tr>");
            }
        }
        out.println("</table>");
    }

    /* ========================= QUERY BUILDER ========================= */

    private PreparedStatement prepareStatement(Connection con, String type,
                                               String startDate, String endDate, String status) throws Exception {

        String sql = buildQuery(type, startDate, endDate, status);
        PreparedStatement ps = con.prepareStatement(sql);
        int idx = 1;

        if (startDate != null && !startDate.isEmpty()) ps.setString(idx++, startDate);
        if (endDate != null && !endDate.isEmpty()) ps.setString(idx++, endDate);
        if (status != null && !status.isEmpty()) ps.setString(idx++, status);

        return ps;
    }

    private String buildQuery(String type, String startDate, String endDate, String status) {

        switch (type) {

        case "hospitals":
            return "SELECT h.id, h.name, h.location, h.organisation_type, h.verification_status, h.updated_at, u.email " +
                   "FROM hospitals h LEFT JOIN users u ON h.admin_id = u.id " +
                   buildFilter("h.updated_at", startDate, endDate, "h.verification_status", status);


        case "doctors":
            return "SELECT d.id, d.name, d.specialization, d.qualification, d.experience_years, d.consultation_fee, " +
                   "d.profile_status, h.name, d.updated_at " +
                   "FROM doctors d LEFT JOIN hospitals h ON d.hospital_id = h.id " +
                   buildFilter("d.updated_at", startDate, endDate, "d.profile_status", status);


        case "patients":
            return "SELECT p.id, p.name, p.gender, p.age, p.blood_group, p.contact, p.email " +
                   "FROM patients p " +
                   buildFilter(null, null, null, null, null);


            case "appointments":
                return "SELECT a.id, a.appointment_date, a.status, d.name, p.name, h.name " +
                       "FROM appointments a " +
                       "JOIN doctors d ON a.doctor_id = d.id " +
                       "JOIN patients p ON a.patient_id = p.id " +
                       "JOIN hospitals h ON a.hospital_id = h.id " +
                       buildFilter("a.appointment_date", startDate, endDate, "a.status", status);


            case "financial":
                return "SELECT a.appointment_date, d.name, p.name, h.name, d.consultation_fee " +
                       "FROM appointments a " +
                       "JOIN doctors d ON a.doctor_id = d.id " +
                       "JOIN patients p ON a.patient_id = p.id " +
                       "JOIN hospitals h ON a.hospital_id = h.id " +
                       "WHERE a.status='completed'";


            case "user_activity":
                return "SELECT id, name, email, role, status, created_at FROM users";


            default:
                return "SELECT 1";
        }
    }

    private String buildFilter(String dateCol, String start, String end, String statusCol, String status) {
        StringBuilder sb = new StringBuilder(" WHERE 1=1 ");

        if (dateCol != null && start != null && !start.isEmpty()) {
            sb.append("AND DATE(").append(dateCol).append(") >= ? ");
        }

        if (dateCol != null && end != null && !end.isEmpty()) {
            sb.append("AND DATE(").append(dateCol).append(") <= ? ");
        }

        if (statusCol != null && status != null && !status.isEmpty()) {
            sb.append("AND ").append(statusCol).append(" = ? ");
        }

        return sb.toString();
    }


    /* ========================= UTIL ========================= */

    private String[] getColumnHeaders(String type) {
        switch (type) {
            case "hospitals": return new String[]{"ID","Hospital","Location","Type","Status","Updated","Admin Email"};
            case "doctors": return new String[]{"ID","Doctor","Specialization","Qualification","Experience","Fee","Status","Hospital","Updated"};
            case "patients": return new String[]{"ID","Name","Gender","Age","Blood Group","Contact","Email"};
            case "appointments": return new String[]{"ID","Date","Status","Doctor","Patient","Hospital"};
            case "financial": return new String[]{"Date","Doctor","Patient","Hospital","Amount"};
            case "user_activity": return new String[]{"ID","Name","Email","Role","Status","Created"};
            default: return new String[]{"Data"};
        }
    }

    private void writeHTMLHeader(PrintWriter out, String title) {
        out.println("<html><body><h2>CareSuite - " + title.toUpperCase() + "</h2>");
    }

    private void writeHTMLFooter(PrintWriter out) {
        out.println("<br><small>Generated on: " +
                new SimpleDateFormat("dd/MM/yyyy HH:mm:ss").format(new Date()) +
                "</small></body></html>");
    }

    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        doPost(req, res);
    }
}
