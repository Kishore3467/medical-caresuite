package com.hospital.controller;

import com.hospital.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/BookRoomServlet")
public class BookRoomServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int roomId = Integer.parseInt(request.getParameter("room_id"));
        int bedNumber = Integer.parseInt(request.getParameter("bed_number"));
        int patientId = Integer.parseInt(request.getParameter("patient_id"));
        int handledBy = Integer.parseInt(request.getParameter("handled_by"));

        try (Connection con = DBConnection.getConnection()) {

            con.setAutoCommit(false); // 🔒 start transaction

            // 1️⃣ Lock bed row
            PreparedStatement check = con.prepareStatement(
                "SELECT allocation_id FROM room_allocation " +
                "WHERE room_id=? AND bed_number=? AND vacated_at IS NULL FOR UPDATE"
            );
            check.setInt(1, roomId);
            check.setInt(2, bedNumber);

            ResultSet rs = check.executeQuery();
            if (rs.next()) {
                con.rollback();
                response.sendRedirect("room_allocation.jsp?error=bed_taken");
                return;
            }

            // 2️⃣ Insert booking
            PreparedStatement insert = con.prepareStatement(
                "INSERT INTO room_allocation " +
                "(room_id, bed_number, patient_id, admission_id, status, handled_by) " +
                "VALUES (?, ?, ?, ?, 'OCCUPIED', ?)"
            );

            insert.setInt(1, roomId);
            insert.setInt(2, bedNumber);
            insert.setInt(3, patientId);

            String admissionId = request.getParameter("admission_id");
            if (admissionId != null && !admissionId.isEmpty()) {
                insert.setInt(4, Integer.parseInt(admissionId));
            } else {
                insert.setNull(4, Types.INTEGER);
            }

            insert.setInt(5, handledBy);
            insert.executeUpdate();

            con.commit(); // ✅ success
            response.sendRedirect("room_allocation.jsp?success=1");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("room_allocation.jsp?error=db");
        }
    }
}

