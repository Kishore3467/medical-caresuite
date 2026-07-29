<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page import="com.hospital.util.DBConnection" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="org.json.JSONObject" %>

<%
    if(session == null || session.getAttribute("user_id") == null || 
       !"receptionist".equals(session.getAttribute("role"))) {
        response.sendRedirect("login.jsp");
        return;
    }

    Integer hid = (Integer) session.getAttribute("hospital_id");
    if(hid == null) { response.sendRedirect("login.jsp"); return; }
    int hospitalId = hid.intValue();
    String hospitalName = (String) session.getAttribute("hospitalName");
    String username = (String) session.getAttribute("rs_name");
    int receptionistId = (Integer) session.getAttribute("user_id");
    
    List<Map<String, String>> availableRooms = new ArrayList<>();
    List<Map<String, String>> occupiedRooms = new ArrayList<>();
    List<Map<String, String>> cleaningRooms = new ArrayList<>();
    List<Map<String, String>> allPatients = new ArrayList<>();
    List<Map<String, String>> currentBookings = new ArrayList<>();
    List<Map<String, String>> recentCheckouts = new ArrayList<>();
    
    int totalRooms = 0, totalBeds = 0, availableBeds = 0, occupiedBeds = 0, cleaningBeds = 0;
    double dailyRevenue = 0.0;
    String razorpayKeyId = "rzp_live_RQyQuv9T5qsyyv";
    
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    
    try {
        con = DBConnection.getConnection();
        if(hospitalName == null) {
            ps = con.prepareStatement("SELECT name FROM hospitals WHERE id=?");
            ps.setInt(1, hospitalId);
            rs = ps.executeQuery();
            if(rs.next()) hospitalName = rs.getString("name");
            rs.close(); ps.close();
        }
        
        ps = con.prepareStatement(
            "SELECT r.room_id, r.room_number, r.room_type, r.floor, r.bed_count, r.charge_per_day, " +
            "COUNT(CASE WHEN ra.status = 'OCCUPIED' THEN 1 END) AS occupied_beds " +
            "FROM rooms r LEFT JOIN room_allocation ra ON r.room_id = ra.room_id AND ra.vacated_at IS NULL " +
            "WHERE r.hospital_id = ? AND r.is_active = 1 " +
            "GROUP BY r.room_id, r.room_number, r.room_type, r.floor, r.bed_count, r.charge_per_day " +
            "ORDER BY r.room_type, r.room_number");
        ps.setInt(1, hospitalId);
        rs = ps.executeQuery();
        while(rs.next()) {
            int roomId = rs.getInt("room_id");
            int bedCount = rs.getInt("bed_count");
            int occupied = rs.getInt("occupied_beds");
            int available = bedCount - occupied;
            Map<String, String> room = new HashMap<>();
            room.put("room_id", String.valueOf(roomId));
            room.put("room_number", rs.getString("room_number"));
            room.put("room_type", rs.getString("room_type"));
            room.put("floor", rs.getString("floor") != null ? rs.getString("floor") : "N/A");
            room.put("bed_count", String.valueOf(bedCount));
            room.put("available_beds", String.valueOf(available));
            room.put("occupied_beds", String.valueOf(occupied));
            room.put("charge_per_day", String.format("%.2f", rs.getDouble("charge_per_day")));
            PreparedStatement psBeds = con.prepareStatement(
                "SELECT ra.status FROM room_allocation ra WHERE ra.room_id = ? AND ra.vacated_at IS NULL");
            psBeds.setInt(1, roomId);
            ResultSet rsBeds = psBeds.executeQuery();
            int cleaningCount = 0;
            while(rsBeds.next()) if("CLEANING".equals(rsBeds.getString("status"))) cleaningCount++;
            rsBeds.close(); psBeds.close();
            room.put("cleaning_beds", String.valueOf(cleaningCount));
            totalRooms++; totalBeds += bedCount; occupiedBeds += occupied;
            availableBeds += available; cleaningBeds += cleaningCount;
            dailyRevenue += rs.getDouble("charge_per_day") * occupied;
            if(occupied == 0) availableRooms.add(room);
            else { occupiedRooms.add(room); if(cleaningCount > 0) cleaningRooms.add(room); }
        }
        rs.close(); ps.close();
        
        ps = con.prepareStatement(
            "SELECT ra.allocation_id, ra.room_id, ra.patient_id, ra.assigned_at, ra.status, ra.handled_by, " +
            "r.room_number, r.room_type, r.floor, r.charge_per_day, " +
            "p.name as patient_name, p.age, p.gender, p.contact, p.email, u.name as handled_by_name " +
            "FROM room_allocation ra JOIN rooms r ON ra.room_id = r.room_id " +
            "JOIN patients p ON ra.patient_id = p.id LEFT JOIN users u ON ra.handled_by = u.id " +
            "WHERE r.hospital_id = ? AND ra.vacated_at IS NULL ORDER BY ra.assigned_at DESC");
        ps.setInt(1, hospitalId);
        rs = ps.executeQuery();
        while(rs.next()) {
            Map<String, String> booking = new HashMap<>();
            booking.put("allocation_id", String.valueOf(rs.getInt("allocation_id")));
            booking.put("room_id", String.valueOf(rs.getInt("room_id")));
            booking.put("patient_id", String.valueOf(rs.getInt("patient_id")));
            booking.put("room_number", rs.getString("room_number"));
            booking.put("room_type", rs.getString("room_type"));
            booking.put("floor", rs.getString("floor"));
            booking.put("charge_per_day", String.format("%.2f", rs.getDouble("charge_per_day")));
            booking.put("patient_name", rs.getString("patient_name"));
            booking.put("age", String.valueOf(rs.getInt("age")));
            booking.put("gender", rs.getString("gender"));
            booking.put("contact", rs.getString("contact"));
            booking.put("assigned_at", rs.getTimestamp("assigned_at").toString());
            booking.put("status", rs.getString("status"));
            booking.put("handled_by", rs.getString("handled_by_name"));
            currentBookings.add(booking);
        }
        rs.close(); ps.close();
        
        ps = con.prepareStatement(
            "SELECT ra.allocation_id, ra.room_id, ra.patient_id, ra.assigned_at, ra.vacated_at, ra.status, " +
            "r.room_number, r.room_type, p.name as patient_name, p.age, p.gender " +
            "FROM room_allocation ra JOIN rooms r ON ra.room_id = r.room_id " +
            "JOIN patients p ON ra.patient_id = p.id " +
            "WHERE r.hospital_id = ? AND ra.vacated_at IS NOT NULL " +
            "AND ra.vacated_at >= DATE_SUB(NOW(), INTERVAL 7 DAY) ORDER BY ra.vacated_at DESC LIMIT 10");
        ps.setInt(1, hospitalId);
        rs = ps.executeQuery();
        while(rs.next()) {
            Map<String, String> checkout = new HashMap<>();
            checkout.put("allocation_id", String.valueOf(rs.getInt("allocation_id")));
            checkout.put("room_number", rs.getString("room_number"));
            checkout.put("room_type", rs.getString("room_type"));
            checkout.put("patient_name", rs.getString("patient_name"));
            checkout.put("age", String.valueOf(rs.getInt("age")));
            checkout.put("gender", rs.getString("gender"));
            checkout.put("assigned_at", rs.getTimestamp("assigned_at").toString());
            checkout.put("vacated_at", rs.getTimestamp("vacated_at").toString());
            checkout.put("status", rs.getString("status"));
            recentCheckouts.add(checkout);
        }
        rs.close(); ps.close();
        
        ps = con.prepareStatement(
            "SELECT id, name, age, gender, contact, email FROM patients " +
            "WHERE id NOT IN (SELECT DISTINCT patient_id FROM room_allocation WHERE vacated_at IS NULL) ORDER BY name");
        rs = ps.executeQuery();
        while(rs.next()) {
            Map<String, String> patient = new HashMap<>();
            patient.put("id", String.valueOf(rs.getInt("id")));
            patient.put("name", rs.getString("name"));
            patient.put("age", String.valueOf(rs.getInt("age")));
            patient.put("gender", rs.getString("gender"));
            patient.put("contact", rs.getString("contact"));
            patient.put("email", rs.getString("email"));
            allPatients.add(patient);
        }
        rs.close(); ps.close();
    } catch(Exception e) {
        e.printStackTrace();
    } finally {
        try { if(rs != null) rs.close(); } catch(Exception e) {}
        try { if(ps != null) ps.close(); } catch(Exception e) {}
        try { if(con != null) con.close(); } catch(Exception e) {}
    }
    
    double occupancyRate = 0, availabilityRate = 0, cleaningRate = 0;
    if(totalBeds > 0) {
        occupancyRate = (occupiedBeds * 100.0) / totalBeds;
        availabilityRate = (availableBeds * 100.0) / totalBeds;
        cleaningRate = (cleaningBeds * 100.0) / totalBeds;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Allocation | <%= hospitalName %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.6/css/dataTables.bootstrap5.min.css">
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet">
    <script src="https://checkout.razorpay.com/v1/checkout.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>
    
    <style>
        :root {
            --primary: #2e7d32;
            --primary-light: #4caf50;
            --primary-dark: #1b5e20;
            --primary-extra-dark: #0f3d1f;
            --secondary: #26a69a;
            --accent: #29b6f6;
            --success: #4caf50;
            --warning: #ffc107;
            --danger: #f44336;
            --info: #29b6f6;
            --light: #f8f9fa;
            --dark: #212529;
            --text: #212529;
            --text-muted: #6c757d;
            --border: #e9ecef;
            --shadow: 0 2px 10px rgba(46,125,50,0.08);
            --shadow-lg: 0 4px 20px rgba(46,125,50,0.12);
            --shadow-xl: 0 8px 30px rgba(46,125,50,0.15);
            --radius: 10px;
            --radius-sm: 6px;
            --transition: all 0.3s ease;
        }

        body {
            font-family: 'Inter', 'Segoe UI', system-ui, -apple-system, sans-serif;
            background: linear-gradient(135deg, #F0FDF4 0%, #F9FAFB 100%);
            color: var(--text);
            line-height: 1.6;
            min-height: 100vh;
        }

        ::-webkit-scrollbar { width: 8px; height: 8px; }
        ::-webkit-scrollbar-track { background: var(--light); border-radius: 10px; }
        ::-webkit-scrollbar-thumb { background: var(--primary); border-radius: 10px; }
        ::-webkit-scrollbar-thumb:hover { background: var(--primary-dark); }

        .sidebar {
            background: var(--primary-dark);
            color: white;
            height: 100vh;
            position: fixed;
            width: 280px;
            box-shadow: 0 20px 25px rgba(0,0,0,0.15);
            z-index: 1000;
            transition: all 0.3s cubic-bezier(0.4,0,0.2,1);
            border-right: 1px solid rgba(255,255,255,0.1);
        }
        .sidebar-header { padding: 1.5rem; border-bottom: 1px solid rgba(255,255,255,0.15); background: rgba(255,255,255,0.05); }
        .brand { display: flex; align-items: center; gap: 0.75rem; }
        .brand-icon { width: 40px; height: 40px; border-radius: 12px; background: linear-gradient(135deg,rgba(255,255,255,0.2),rgba(255,255,255,0.1)); display: flex; align-items: center; justify-content: center; font-size: 1.25rem; box-shadow: 0 4px 12px rgba(0,0,0,0.1); }
        .brand-text { font-size: 1.25rem; font-weight: 700; background: linear-gradient(135deg,#FFFFFF 0%,#D1FAE5 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text; }
        .receptionist-profile { padding: 1.5rem; text-align: center; border-bottom: 1px solid rgba(255,255,255,0.15); background: rgba(255,255,255,0.05); }
        .receptionist-avatar { width: 80px; height: 80px; border-radius: 50%; background: linear-gradient(135deg,rgba(255,255,255,0.2),rgba(255,255,255,0.1)); display: flex; align-items: center; justify-content: center; font-size: 2rem; margin: 0 auto 1rem; box-shadow: 0 8px 20px rgba(0,0,0,0.2); border: 3px solid rgba(255,255,255,0.2); }
        .receptionist-profile h6 { color: white; font-size: 1.1rem; margin-bottom: 0.5rem; font-weight: 600; }
        .receptionist-profile .small { color: rgba(255,255,255,0.9); font-size: 0.85rem; }
        .nav-menu { list-style: none; padding: 1rem 0; margin: 0; }
        .nav-item { margin: 0.25rem 0; }
        .nav-link { color: rgba(255,255,255,0.85); text-decoration: none; padding: 0.875rem 1.5rem; margin: 0 0.5rem; border-radius: 8px; display: flex; align-items: center; gap: 1rem; transition: all 0.3s cubic-bezier(0.4,0,0.2,1); position: relative; overflow: hidden; }
        .nav-link::before { content:''; position:absolute; left:0; top:0; height:100%; width:4px; background:white; transform:translateX(-100%); transition:transform 0.3s ease; }
        .nav-link:hover { background: rgba(255,255,255,0.12); color: white; transform: translateX(5px); }
        .nav-link:hover::before, .nav-link.active::before { transform: translateX(0); }
        .nav-link.active { background: rgba(255,255,255,0.15); color: white; }
        .nav-icon { font-size: 1.1rem; width: 24px; text-align: center; }
        .nav-text { font-weight: 500; font-size: 0.95rem; }
        .border-white-10 { border-color: rgba(255,255,255,0.1) !important; }

        .main-content { margin-left: 280px; padding: 2rem; }
        .dashboard-header { background: linear-gradient(135deg,#FFFFFF 0%,#F0FDF4 100%); border-radius: var(--radius); box-shadow: var(--shadow); padding: 1.75rem 2rem; margin-bottom: 2rem; border: 1px solid var(--primary-light); position: relative; overflow: hidden; }
        .dashboard-header::before { content:''; position:absolute; top:0; left:0; width:100%; height:4px; background: linear-gradient(90deg,var(--primary),var(--primary-dark)); }
        .user-profile { display: flex; align-items: center; gap: 1rem; padding: 0.75rem 1.25rem; background: var(--primary-light); border-radius: var(--radius); border: 1px solid var(--border); }
        .user-avatar { width: 48px; height: 48px; border-radius: 50%; background: linear-gradient(135deg,var(--primary),var(--primary-dark)); display: flex; align-items: center; justify-content: center; color: white; font-size: 1.25rem; }

        .stats-grid { display: grid; grid-template-columns: repeat(auto-fit,minmax(240px,1fr)); gap: 1.5rem; margin-bottom: 2rem; }
        .stat-card { background: linear-gradient(135deg,#FFFFFF 0%,#F0FDF4 100%); border-radius: var(--radius); padding: 1.75rem; box-shadow: var(--shadow); display: flex; align-items: center; gap: 1.5rem; transition: var(--transition); border: 1px solid var(--border); }
        .stat-card:hover { transform: translateY(-5px); box-shadow: var(--shadow-xl); border-color: var(--primary); }
        .stat-icon { width: 70px; height: 70px; border-radius: 20px; display: flex; align-items: center; justify-content: center; font-size: 1.75rem; }
        .stat-icon.success { background: linear-gradient(135deg,#10B981,#059669); color: white; }
        .stat-icon.warning { background: linear-gradient(135deg,#F59E0B,#D97706); color: white; }
        .stat-icon.danger { background: linear-gradient(135deg,#EF4444,#DC2626); color: white; }
        .stat-icon.primary { background: linear-gradient(135deg,#3B82F6,#1D4ED8); color: white; }
        .stat-content h3 { font-size: 2rem; font-weight: 700; color: var(--dark); margin-bottom: 0.25rem; }
        .stat-content p { color: var(--text-muted); margin-bottom: 0; font-size: 0.9rem; }

        .card { border: none; border-radius: var(--radius); box-shadow: var(--shadow); margin-bottom: 1.5rem; background: linear-gradient(135deg,#FFFFFF 0%,#F9FAFB 100%); border: 1px solid var(--border); transition: var(--transition); }
        .card:hover { box-shadow: var(--shadow-lg); }
        .card-header { background: linear-gradient(135deg,#FFFFFF 0%,#F0FDF4 100%); border-bottom: 2px solid var(--primary-light); padding: 1.25rem 1.5rem; font-weight: 600; color: var(--dark); border-radius: var(--radius) var(--radius) 0 0; }
        .card-header i { color: var(--primary); margin-right: 0.5rem; }

        .room-card { border: 1px solid var(--border); border-radius: var(--radius); padding: 1.5rem; margin-bottom: 1.5rem; transition: var(--transition); background: white; box-shadow: var(--shadow); }
        .room-card:hover { border-color: var(--primary); box-shadow: var(--shadow-lg); transform: translateY(-3px); }
        .room-type-badge { padding: 0.5rem 1rem; border-radius: 20px; font-size: 0.8rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.5px; }
        .type-general { background: linear-gradient(135deg,#D1FAE5,#A7F3D0); color: #047857; }
        .type-private { background: linear-gradient(135deg,#DBEAFE,#BFDBFE); color: #1D4ED8; }
        .type-semi-private { background: linear-gradient(135deg,#F3E8FF,#E9D5FF); color: #7C3AED; }
        .type-icu { background: linear-gradient(135deg,#FEE2E2,#FECACA); color: #DC2626; }
        .type-ward { background: linear-gradient(135deg,#FEF3C7,#FDE68A); color: #D97706; }

        .bed-container { display: flex; flex-wrap: wrap; gap: 0.5rem; margin-top: 1rem; }
        .bed { width: 40px; height: 40px; border-radius: 8px; display: flex; align-items: center; justify-content: center; font-size: 0.9rem; font-weight: 600; cursor: pointer; transition: var(--transition); }
        .bed-available { background: linear-gradient(135deg,#D1FAE5,#A7F3D0); color: #047857; border: 2px solid #10B981; }
        .bed-available:hover { background: linear-gradient(135deg,#A7F3D0,#6EE7B7); transform: scale(1.1); }
        .bed-occupied { background: linear-gradient(135deg,#FEE2E2,#FECACA); color: #DC2626; border: 2px solid #EF4444; cursor: not-allowed; }
        .bed-cleaning { background: linear-gradient(135deg,#FEF3C7,#FDE68A); color: #D97706; border: 2px solid #F59E0B; cursor: not-allowed; }
        .bed-selected { background: linear-gradient(135deg,var(--primary),var(--primary-dark)); color: white; border-color: var(--primary); transform: scale(1.1); box-shadow: 0 0 0 3px rgba(16,185,129,0.3); }

        /* ============================================================
           NEW TAB BUTTON STYLES — replaces plain Bootstrap nav-tabs
           ============================================================ */
        .tab-nav-cards {
            display: flex;
            gap: 14px;
            flex-wrap: wrap;
            margin-bottom: 1.75rem;
        }

        .tab-nav-btn {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 14px 20px;
            border-radius: 12px;
            border: 1.5px solid var(--border);
            background: white;
            cursor: pointer;
            text-decoration: none;
            color: var(--text);
            transition: all 0.25s ease;
            min-width: 170px;
            box-shadow: 0 1px 4px rgba(46,125,50,0.06);
            position: relative;
        }

        .tab-nav-btn:hover {
            border-color: var(--primary);
            box-shadow: var(--shadow-lg);
            transform: translateY(-2px);
            color: var(--text);
        }

        .tab-nav-btn.active {
            border: 2px solid var(--primary);
            background: linear-gradient(135deg, #f0fdf4, #ffffff);
            box-shadow: 0 4px 16px rgba(46,125,50,0.15);
        }

        .tab-nav-btn.active .tab-btn-icon {
            background: var(--primary);
            color: white;
        }

        .tab-btn-icon {
            width: 38px;
            height: 38px;
            border-radius: 9px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1rem;
            flex-shrink: 0;
            transition: var(--transition);
            background: #e8f5e9;
            color: var(--primary);
        }

        .tab-nav-btn:not(.active) .tab-btn-icon.icon-info {
            background: #e3f2fd;
            color: #1565c0;
        }
        .tab-nav-btn:not(.active) .tab-btn-icon.icon-teal {
            background: #e0f2f1;
            color: #00695c;
        }
        .tab-nav-btn:not(.active) .tab-btn-icon.icon-amber {
            background: #fff8e1;
            color: #f57f17;
        }

        .tab-btn-label {
            font-size: 0.92rem;
            font-weight: 600;
            color: var(--dark);
            margin-bottom: 2px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .tab-btn-sub {
            font-size: 0.78rem;
            color: var(--text-muted);
        }

        .tab-count-badge {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: var(--primary);
            color: white;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 700;
            min-width: 20px;
            height: 20px;
            padding: 0 6px;
            line-height: 1;
        }

        .tab-nav-btn:not(.active) .tab-count-badge {
            background: #aaa;
        }

        /* Payment + QR */
        .payment-method-card { border: 2px solid var(--border); border-radius: var(--radius); padding: 1.5rem; cursor: pointer; transition: var(--transition); text-align: center; height: 100%; }
        .payment-method-card:hover { border-color: var(--primary); transform: translateY(-3px); box-shadow: var(--shadow); }
        .payment-method-card.selected { border-color: var(--primary); background: var(--primary-light); }
        .payment-method-icon { font-size: 2.5rem; margin-bottom: 1rem; color: var(--primary); }
        .payment-method-title { font-weight: 600; margin-bottom: 0.5rem; }
        .payment-method-desc { font-size: 0.85rem; color: var(--text-muted); }
        .qr-container { background: white; padding: 1rem; border-radius: var(--radius); display: inline-block; margin: 1rem auto; box-shadow: var(--shadow); }
        #qrcode { display: flex; justify-content: center; align-items: center; min-height: 200px; }
        #qrcode img { margin: 0 auto; }
        .upi-payment-section { background: var(--light); border-radius: var(--radius); padding: 1.5rem; margin-top: 1rem; border: 1px dashed var(--primary); }
        .upi-id-display { font-family: monospace; font-size: 1.1rem; padding: 0.75rem; background: white; border-radius: var(--radius); border: 1px solid var(--border); margin-bottom: 1rem; }
        .payment-status { padding: 1rem; border-radius: var(--radius); margin-top: 1rem; display: none; }
        .payment-status.success { display:block; background: linear-gradient(135deg,#D1FAE5,#A7F3D0); border: 1px solid var(--primary); color: var(--primary-dark); }
        .payment-status.pending { display:block; background: linear-gradient(135deg,#FEF3C7,#FDE68A); border: 1px solid var(--warning); }
        .payment-status.failed { display:block; background: linear-gradient(135deg,#FEE2E2,#FECACA); border: 1px solid var(--danger); color: var(--danger); }
        .razorpay-button { background: linear-gradient(135deg,#3399ff,#0066cc); color: white; border: none; padding: 0.875rem 2rem; border-radius: var(--radius-sm); font-weight: 600; transition: var(--transition); width: 100%; margin-top: 1rem; }
        .razorpay-button:hover { background: linear-gradient(135deg,#0066cc,#004999); transform: translateY(-2px); }

        .btn-primary-custom { background: linear-gradient(135deg,var(--primary),var(--primary-dark)); color: white; border: none; padding: 0.875rem 2rem; border-radius: var(--radius-sm); font-weight: 600; transition: var(--transition); cursor: pointer; }
        .btn-primary-custom:disabled { opacity: 0.6; cursor: not-allowed; }
        .btn-primary-custom:not(:disabled):hover { transform: translateY(-2px); box-shadow: 0 8px 20px rgba(46,125,50,0.3); }

        @media (max-width: 992px) {
            .sidebar { width: 80px; }
            .sidebar .nav-text, .sidebar .brand-text, .receptionist-profile .small, .receptionist-profile h6 { display: none; }
            .main-content { margin-left: 80px; }
            .nav-link { justify-content: center; padding: 0.875rem; }
            .receptionist-avatar { width: 50px; height: 50px; font-size: 1.25rem; }
            .tab-nav-cards { gap: 10px; }
            .tab-nav-btn { min-width: 140px; padding: 12px 14px; }
        }

        @media (max-width: 768px) {
            .sidebar { transform: translateX(-100%); width: 280px; }
            .sidebar.show { transform: translateX(0); }
            .main-content { margin-left: 0; }
            .mobile-menu-btn { position: fixed; top: 1rem; left: 1rem; z-index: 1001; background: #10B981; color: white; border: none; border-radius: 6px; width: 48px; height: 48px; display: flex; align-items: center; justify-content: center; font-size: 1.25rem; }
            .tab-nav-btn { min-width: calc(50% - 7px); }
        }
    </style>
</head>
<body>
    <button class="mobile-menu-btn d-lg-none" onclick="toggleSidebar()">
        <i class="fas fa-bars"></i>
    </button>

    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand-icon"><img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;"></div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        <div class="receptionist-profile">
            <div class="receptionist-avatar"><i class="fas fa-user-tie"></i></div>
            <h6 class="mb-2 fw-bold"><%= username %></h6>
            <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Receptionist</p>
            <p class="small mt-2 mb-0 opacity-75"><i class="fas fa-hospital me-1"></i> <%= hospitalName != null ? hospitalName : "Hospital" %></p>
        </div>
        <ul class="nav-menu">
            <li class="nav-item"><a href="receptionist_dashboard.jsp" class="nav-link"><i class="fas fa-home nav-icon"></i><span class="nav-text">Dashboard</span></a></li>
            <li class="nav-item"><a href="Manage_Appointments.jsp" class="nav-link"><i class="fas fa-calendar-plus nav-icon"></i><span class="nav-text">Manage Appointments</span></a></li>
            <li class="nav-item"><a href="patient_registration.jsp" class="nav-link"><i class="fas fa-user-plus nav-icon"></i><span class="nav-text">Patient Registration</span></a></li>
            <li class="nav-item"><a href="room_allocation.jsp" class="nav-link active"><i class="fas fa-bed nav-icon"></i><span class="nav-text">Room Allocation</span></a></li>
            <li class="nav-item"><a href="receptionists_reports.jsp" class="nav-link"><i class="fas fa-chart-bar nav-icon"></i><span class="nav-text">Reports</span></a></li>
            <li class="nav-item mt-4 pt-3 border-top border-white-10 mx-3"><a href="logout.jsp" class="nav-link"><i class="fas fa-sign-out-alt nav-icon"></i><span class="nav-text">Logout</span></a></li>
        </ul>
    </div>

    <div class="main-content">
        <div class="dashboard-header">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1 class="h3 mb-1">Room Allocation Management</h1>
                    <p class="text-muted mb-0">Welcome back, <strong><%= username %></strong></p>
                    <small class="text-muted"><i class="fas fa-hospital me-1"></i> <%= hospitalName %></small>
                </div>
                <div class="user-profile">
                    <div class="user-avatar"><i class="fas fa-user-tie"></i></div>
                    <div>
                        <h6 class="mb-0"><%= username %></h6>
                        <small class="text-muted">Receptionist</small>
                    </div>
                </div>
            </div>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon success"><i class="fas fa-bed"></i></div>
                <div class="stat-content"><h3><%= availableBeds %></h3><p>Available Beds</p></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon danger"><i class="fas fa-user-injured"></i></div>
                <div class="stat-content"><h3><%= occupiedBeds %></h3><p>Occupied Beds</p></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon warning"><i class="fas fa-broom"></i></div>
                <div class="stat-content"><h3><%= cleaningBeds %></h3><p>Cleaning Beds</p></div>
            </div>
            <div class="stat-card">
                <div class="stat-icon primary"><i class="fas fa-money-bill-wave"></i></div>
                <div class="stat-content"><h3>₹<%= String.format("%.2f", dailyRevenue) %></h3><p>Daily Revenue</p></div>
            </div>
        </div>

        <div class="card mb-4">
            <div class="card-header"><i class="fas fa-chart-pie me-2"></i>Bed Occupancy Overview</div>
            <div class="card-body">
                <div class="row align-items-center">
                    <div class="col-md-8">
                        <div class="progress mb-3" style="height: 20px;">
                            <div class="progress-bar bg-success" style="width: <%= availabilityRate %>%">Available <%= String.format("%.1f", availabilityRate) %>%</div>
                            <div class="progress-bar bg-danger" style="width: <%= occupancyRate %>%">Occupied <%= String.format("%.1f", occupancyRate) %>%</div>
                            <div class="progress-bar bg-warning" style="width: <%= cleaningRate %>%">Cleaning <%= String.format("%.1f", cleaningRate) %>%</div>
                        </div>
                    </div>
                    <div class="col-md-4 text-end">
                        <small class="text-muted">Total Beds: <%= totalBeds %> | Rooms: <%= totalRooms %></small>
                    </div>
                </div>
            </div>
        </div>

        <!-- ============================================================
             NEW VISUAL TAB NAVIGATION BUTTONS
             ============================================================ -->
        <div class="tab-nav-cards" id="tabNavCards">
            <button class="tab-nav-btn active" onclick="switchTab('book', this)">
                <div class="tab-btn-icon">
                    <i class="fas fa-plus-circle"></i>
                </div>
                <div>
                    <div class="tab-btn-label">New Booking</div>
                    <div class="tab-btn-sub">Assign a bed to patient</div>
                </div>
            </button>

            <button class="tab-nav-btn" onclick="switchTab('current', this)">
                <div class="tab-btn-icon icon-info">
                    <i class="fas fa-users"></i>
                </div>
                <div>
                    <div class="tab-btn-label">
                        Current Bookings
                        <span class="tab-count-badge"><%= currentBookings.size() %></span>
                    </div>
                    <div class="tab-btn-sub">Active admissions</div>
                </div>
            </button>

            <button class="tab-nav-btn" onclick="switchTab('availability', this)">
                <div class="tab-btn-icon icon-teal">
                    <i class="fas fa-search"></i>
                </div>
                <div>
                    <div class="tab-btn-label">Room Availability</div>
                    <div class="tab-btn-sub">View all room status</div>
                </div>
            </button>

            <button class="tab-nav-btn" onclick="switchTab('checkout', this)">
                <div class="tab-btn-icon icon-amber">
                    <i class="fas fa-history"></i>
                </div>
                <div>
                    <div class="tab-btn-label">
                        Recent Checkouts
                        <span class="tab-count-badge"><%= recentCheckouts.size() %></span>
                    </div>
                    <div class="tab-btn-sub">Last 7 days</div>
                </div>
            </button>
        </div>

        <!-- Tab Content Panes -->
        <div id="tab-book" class="tab-pane-content">
            <div class="row">
                <div class="col-lg-8">
                    <div class="card">
                        <div class="card-header"><i class="fas fa-bed me-2"></i>Available Rooms & Beds</div>
                        <div class="card-body">
                            <div class="row" id="roomsGrid">
                                <% for(Map<String, String> room : availableRooms) {
                                    int bedCount = Integer.parseInt(room.get("bed_count"));
                                    int available = Integer.parseInt(room.get("available_beds"));
                                    String roomTypeClass = "type-general";
                                    if("PRIVATE".equals(room.get("room_type"))) roomTypeClass = "type-private";
                                    else if("SEMI_PRIVATE".equals(room.get("room_type"))) roomTypeClass = "type-semi-private";
                                    else if("ICU".equals(room.get("room_type"))) roomTypeClass = "type-icu";
                                    else if("WARD".equals(room.get("room_type"))) roomTypeClass = "type-ward";
                                %>
                                <div class="col-md-6 mb-3">
                                    <div class="room-card">
                                        <div class="d-flex justify-content-between align-items-start mb-3">
                                            <div>
                                                <h5 class="mb-2"><%= room.get("room_number") %></h5>
                                                <span class="room-type-badge <%= roomTypeClass %>"><%= room.get("room_type") %></span>
                                                <span class="badge bg-light text-dark ms-2"><i class="fas fa-layer-group me-1"></i>Floor: <%= room.get("floor") %></span>
                                            </div>
                                            <div class="text-end">
                                                <h4 class="text-primary mb-1">₹<%= room.get("charge_per_day") %></h4>
                                                <small class="text-muted">per day</small>
                                            </div>
                                        </div>
                                        <div class="mb-3">
                                            <small class="text-muted d-block mb-2">Select Bed Number:</small>
                                            <div class="bed-container">
                                                <% for(int i = 1; i <= bedCount; i++) { %>
                                                <div class="bed bed-available"
                                                     onclick="selectBed(this, <%= room.get("room_id") %>, <%= i %>, '<%= room.get("room_number") %>', '<%= room.get("room_type") %>', '<%= room.get("charge_per_day") %>')"
                                                     title="Bed <%= i %> - Available"><%= i %></div>
                                                <% } %>
                                            </div>
                                            <small class="text-muted"><%= available %> of <%= bedCount %> beds available</small>
                                        </div>
                                    </div>
                                </div>
                                <% } %>
                                <% if(availableRooms.isEmpty()) { %>
                                <div class="col-12">
                                    <div class="text-center py-5">
                                        <i class="fas fa-door-closed fa-3x text-muted mb-3"></i>
                                        <h5>No Rooms Available</h5>
                                        <p class="text-muted">All rooms are currently occupied.</p>
                                    </div>
                                </div>
                                <% } %>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-lg-4">
                    <div class="card sticky-top" style="top: 20px;">
                        <div class="card-header"><i class="fas fa-file-alt me-2"></i>Booking Details</div>
                        <div class="card-body">
                            <form id="bookingForm" action="BookRoomServlet" method="post">
                                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                                <input type="hidden" name="handled_by" value="<%= receptionistId %>">
                                <input type="hidden" id="bookingRoomId" name="room_id">
                                <input type="hidden" id="bookingBedNumber" name="bed_number">
                                <input type="hidden" id="bookingDailyCharge" name="daily_charge">
                                <div class="mb-3">
                                    <label class="form-label">Selected Room</label>
                                    <input type="text" id="selectedRoom" class="form-control" readonly placeholder="Select a bed from available rooms">
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Selected Bed</label>
                                    <input type="text" id="selectedBed" class="form-control" readonly>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Daily Charge</label>
                                    <input type="text" id="dailyChargeDisplay" class="form-control" readonly>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Select Patient *</label>
                                    <select id="patientSelect" name="patient_id" class="form-select" required>
                                        <option value="">Select Patient</option>
                                        <% for(Map<String, String> patient : allPatients) { %>
                                        <option value="<%= patient.get("id") %>"><%= patient.get("name") %> (<%= patient.get("age") %> yrs, <%= patient.get("gender") %>)</option>
                                        <% } %>
                                    </select>
                                    <small class="text-muted">Only patients without current bookings shown</small>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Payment Type *</label>
                                    <div class="row g-2">
                                        <div class="col-6">
                                            <div class="payment-method-card" onclick="selectPaymentMethod('cash')">
                                                <div class="payment-method-icon"><i class="fas fa-money-bill-wave"></i></div>
                                                <div class="payment-method-title">Cash</div>
                                                <div class="payment-method-desc">Pay at counter</div>
                                            </div>
                                        </div>
                                        <div class="col-6">
                                            <div class="payment-method-card" onclick="selectPaymentMethod('online')">
                                                <div class="payment-method-icon"><i class="fas fa-mobile-alt"></i></div>
                                                <div class="payment-method-title">Online</div>
                                                <div class="payment-method-desc">UPI / Card / NetBanking</div>
                                            </div>
                                        </div>
                                    </div>
                                    <input type="hidden" id="paymentMethod" name="payment_method" value="cash">
                                </div>
                                <div id="onlinePaymentSection" style="display:none;">
                                    <div class="upi-payment-section">
                                        <h6 class="mb-3"><i class="fas fa-qrcode me-2"></i>Scan to Pay</h6>
                                        <div class="upi-id-display text-center">
                                            <strong>havocmares@okhdfcbank</strong>
                                            <button type="button" class="btn btn-sm btn-outline-primary ms-2" onclick="copyUPI()"><i class="fas fa-copy"></i></button>
                                        </div>
                                        <div class="qr-container" id="qrcode"></div>
                                        <hr>
                                        <h6 class="mb-3">Or Pay via UPI ID</h6>
                                        <div class="input-group mb-3">
                                            <span class="input-group-text"><i class="fas fa-user"></i></span>
                                            <input type="text" class="form-control" id="patientUpiId" placeholder="Enter patient's UPI ID">
                                            <button class="btn btn-primary" type="button" onclick="payWithRazorpay()">Pay Now</button>
                                        </div>
                                        <div id="paymentStatus" class="payment-status">
                                            <i class="fas fa-info-circle me-2"></i><span id="paymentStatusMessage"></span>
                                        </div>
                                        <button type="button" class="razorpay-button" onclick="payWithRazorpay()">
                                            <i class="fas fa-credit-card me-2"></i>Pay with Razorpay
                                        </button>
                                    </div>
                                </div>
                                <div class="mb-3 mt-3">
                                    <label class="form-label">Admission ID (Optional)</label>
                                    <input type="text" name="admission_id" class="form-control" placeholder="If applicable">
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Notes (Optional)</label>
                                    <textarea name="notes" class="form-control" rows="3" placeholder="Special requirements..."></textarea>
                                </div>
                                <div class="alert alert-info">
                                    <h6><i class="fas fa-info-circle me-2"></i>Important</h6>
                                    <p class="small mb-0">Booking confirmed after payment. Room will be marked as occupied.</p>
                                </div>
                                <button type="submit" class="btn-primary-custom w-100" id="bookBtn" disabled>
                                    <i class="fas fa-check me-2"></i> Confirm Booking
                                </button>
                            </form>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div id="tab-current" class="tab-pane-content" style="display:none;">
            <div class="card">
                <div class="card-header">
                    <div class="d-flex justify-content-between align-items-center">
                        <div><i class="fas fa-users me-2"></i>Current Room Bookings</div>
                        <button class="btn btn-sm btn-outline-primary" onclick="window.print()"><i class="fas fa-print me-1"></i> Print List</button>
                    </div>
                </div>
                <div class="card-body">
                    <% if(currentBookings.isEmpty()) { %>
                    <div class="text-center py-5">
                        <i class="fas fa-users-slash fa-3x text-muted mb-3"></i>
                        <h5>No Current Bookings</h5>
                        <p class="text-muted">No active room bookings at the moment</p>
                    </div>
                    <% } else { %>
                    <div class="table-responsive">
                        <table class="table table-hover" id="bookingsTable">
                            <thead class="table-light">
                                <tr>
                                    <th>Patient</th><th>Room Details</th><th>Booked On</th>
                                    <th>Duration</th><th>Status</th><th>Charge/Day</th><th>Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for(Map<String, String> booking : currentBookings) {
                                    java.util.Date assignedDate = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(booking.get("assigned_at"));
                                    java.util.Date now = new java.util.Date();
                                    long diff = now.getTime() - assignedDate.getTime();
                                    long days = diff / (1000*60*60*24);
                                    long hours = (diff % (1000*60*60*24)) / (1000*60*60);
                                %>
                                <tr>
                                    <td>
                                        <strong><%= booking.get("patient_name") %></strong>
                                        <div class="small text-muted"><%= booking.get("age") %> yrs • <%= booking.get("gender") %></div>
                                        <div class="small"><i class="fas fa-phone me-1"></i><%= booking.get("contact") %></div>
                                    </td>
                                    <td>
                                        <strong><%= booking.get("room_number") %></strong>
                                        <div class="small text-muted"><%= booking.get("room_type") %> • Floor <%= booking.get("floor") %></div>
                                    </td>
                                    <td>
                                        <%= new SimpleDateFormat("dd MMM, hh:mm a").format(assignedDate) %>
                                        <div class="small text-muted">by <%= booking.get("handled_by") != null ? booking.get("handled_by") : "System" %></div>
                                    </td>
                                    <td><strong><%= days %> days, <%= hours %> hrs</strong><div class="small text-muted">Ongoing</div></td>
                                    <td><span class="badge <%= "CLEANING".equals(booking.get("status")) ? "bg-warning text-dark" : "bg-danger" %>"><%= booking.get("status") %></span></td>
                                    <td class="fw-bold text-primary">₹<%= booking.get("charge_per_day") %></td>
                                    <td>
                                        <div class="d-flex gap-1">
                                            <% if("OCCUPIED".equals(booking.get("status"))) { %>
                                            <button class="btn btn-sm btn-warning" onclick="markForCleaning(<%= booking.get("allocation_id") %>)" title="Mark for Cleaning"><i class="fas fa-broom"></i></button>
                                            <% } else { %>
                                            <button class="btn btn-sm btn-success" onclick="markAsOccupied(<%= booking.get("allocation_id") %>)" title="Mark Occupied"><i class="fas fa-bed"></i></button>
                                            <% } %>
                                            <button class="btn btn-sm btn-danger" onclick="openCheckoutModal(<%= booking.get("allocation_id") %>, '<%= booking.get("patient_name") %>')" title="Check Out"><i class="fas fa-sign-out-alt"></i></button>
                                        </div>
                                    </td>
                                </tr>
                                <% } %>
                            </tbody>
                        </table>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>

        <div id="tab-availability" class="tab-pane-content" style="display:none;">
            <div class="card">
                <div class="card-header"><i class="fas fa-search me-2"></i>Room Availability Status</div>
                <div class="card-body">
                    <div class="row mb-4">
                        <div class="col-md-6">
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-search"></i></span>
                                <input type="text" id="searchRoom" class="form-control" placeholder="Search by room number, type, or floor...">
                            </div>
                        </div>
                        <div class="col-md-3">
                            <select class="form-select" id="filterType">
                                <option value="all">All Room Types</option>
                                <option value="GENERAL">General</option>
                                <option value="SEMI_PRIVATE">Semi-Private</option>
                                <option value="PRIVATE">Private</option>
                                <option value="ICU">ICU</option>
                                <option value="WARD">Ward</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <select class="form-select" id="filterStatus">
                                <option value="all">All Status</option>
                                <option value="available">Available Only</option>
                                <option value="occupied">Occupied Only</option>
                                <option value="partial">Partially Occupied</option>
                            </select>
                        </div>
                    </div>
                    <div class="row" id="availabilityGrid">
                        <%
                            List<Map<String, String>> allRoomStatus = new ArrayList<>();
                            allRoomStatus.addAll(availableRooms);
                            allRoomStatus.addAll(occupiedRooms);
                            for(Map<String, String> room : allRoomStatus) {
                                int bedCount = Integer.parseInt(room.get("bed_count"));
                                int occupied = Integer.parseInt(room.get("occupied_beds"));
                                int available = Integer.parseInt(room.get("available_beds"));
                                int cleaning = Integer.parseInt(room.get("cleaning_beds"));
                                String roomTypeClass = "type-general";
                                if("PRIVATE".equals(room.get("room_type"))) roomTypeClass = "type-private";
                                else if("SEMI_PRIVATE".equals(room.get("room_type"))) roomTypeClass = "type-semi-private";
                                else if("ICU".equals(room.get("room_type"))) roomTypeClass = "type-icu";
                                else if("WARD".equals(room.get("room_type"))) roomTypeClass = "type-ward";
                                String statusText = "Available";
                                String statusBadge = "bg-success";
                                String roomStatus = "available";
                                if(occupied == bedCount) { statusText = "Fully Occupied"; statusBadge = "bg-danger"; roomStatus = "occupied"; }
                                else if(occupied > 0) { statusText = "Partial (" + available + " free)"; statusBadge = "bg-warning text-dark"; roomStatus = "partial"; }
                        %>
                        <div class="col-md-4 mb-3">
                            <div class="card h-100"
                                 data-room-number="<%= room.get("room_number") %>"
                                 data-room-type="<%= room.get("room_type") %>"
                                 data-floor="<%= room.get("floor") %>"
                                 data-status="<%= roomStatus %>">
                                <div class="card-header">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <h5 class="mb-0"><%= room.get("room_number") %></h5>
                                        <span class="<%= roomTypeClass %> room-type-badge"><%= room.get("room_type") %></span>
                                    </div>
                                </div>
                                <div class="card-body">
                                    <div class="d-flex justify-content-between mb-2"><span class="text-muted">Floor:</span><span><%= room.get("floor") %></span></div>
                                    <div class="d-flex justify-content-between mb-2"><span class="text-muted">Charge/Day:</span><span class="text-primary fw-bold">₹<%= room.get("charge_per_day") %></span></div>
                                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Total Beds:</span><span><%= bedCount %></span></div>
                                    <div class="d-flex justify-content-between mb-1"><span class="text-muted">Occupied:</span><span class="text-danger"><%= occupied %></span></div>
                                    <div class="d-flex justify-content-between mb-2"><span class="text-muted">Available:</span><span class="text-success"><%= available %></span></div>
                                    <% double avPct = (available*100.0)/bedCount; double ocPct = (occupied*100.0)/bedCount; %>
                                    <div class="progress mb-3" style="height:8px;">
                                        <div class="progress-bar bg-success" style="width:<%= avPct %>%"></div>
                                        <div class="progress-bar bg-danger" style="width:<%= ocPct %>%"></div>
                                    </div>
                                    <span class="badge <%= statusBadge %> w-100 text-center py-2"><%= statusText %></span>
                                </div>
                            </div>
                        </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <div id="tab-checkout" class="tab-pane-content" style="display:none;">
            <div class="card">
                <div class="card-header"><i class="fas fa-history me-2"></i>Recent Checkouts (Last 7 Days)</div>
                <div class="card-body">
                    <div class="table-responsive">
                        <table class="table table-hover">
                            <thead class="table-light">
                                <tr><th>Patient</th><th>Room</th><th>Checked In</th><th>Checked Out</th><th>Stay Duration</th><th>Status</th></tr>
                            </thead>
                            <tbody>
                                <% if(recentCheckouts.isEmpty()) { %>
                                <tr><td colspan="6" class="text-center py-5">
                                    <i class="fas fa-history fa-3x text-muted mb-3 d-block"></i>
                                    <h5>No Recent Checkouts</h5>
                                    <p class="text-muted">No patients checked out in the last 7 days</p>
                                </td></tr>
                                <% } else {
                                    for(Map<String, String> checkout : recentCheckouts) {
                                        java.util.Date assignedDate = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(checkout.get("assigned_at"));
                                        java.util.Date vacatedDate = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(checkout.get("vacated_at"));
                                        long diff = vacatedDate.getTime() - assignedDate.getTime();
                                        long days = diff / (1000*60*60*24);
                                        long hours = (diff % (1000*60*60*24)) / (1000*60*60);
                                %>
                                <tr>
                                    <td><strong><%= checkout.get("patient_name") %></strong><div class="small text-muted"><%= checkout.get("age") %> yrs • <%= checkout.get("gender") %></div></td>
                                    <td><%= checkout.get("room_number") %><div class="small text-muted"><%= checkout.get("room_type") %></div></td>
                                    <td><%= new SimpleDateFormat("dd MMM, hh:mm a").format(assignedDate) %></td>
                                    <td><%= new SimpleDateFormat("dd MMM, hh:mm a").format(vacatedDate) %></td>
                                    <td><strong><%= days %> days, <%= hours %> hrs</strong></td>
                                    <td><span class="badge bg-secondary">Checked Out</span></td>
                                </tr>
                                <% } } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Checkout Modal -->
    <div class="modal fade" id="checkoutModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg">
            <div class="modal-content">
                <div class="modal-header">
                    <h5 class="modal-title"><i class="fas fa-sign-out-alt me-2"></i>Patient Checkout</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form id="checkoutForm">
                    <div class="modal-body">
                        <input type="hidden" id="checkoutAllocationId" name="allocation_id">
                        <div class="card mb-3">
                            <div class="card-header bg-light"><h6 class="mb-0"><i class="fas fa-info-circle me-2"></i>Booking Details</h6></div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <table class="table table-sm"><tbody>
                                            <tr><th class="text-muted">Patient:</th><td id="checkoutPatientName"></td></tr>
                                            <tr><th class="text-muted">Age/Gender:</th><td id="checkoutPatientAgeGender"></td></tr>
                                            <tr><th class="text-muted">Contact:</th><td id="checkoutPatientContact"></td></tr>
                                        </tbody></table>
                                    </div>
                                    <div class="col-md-6">
                                        <table class="table table-sm"><tbody>
                                            <tr><th class="text-muted">Room:</th><td id="checkoutRoomDetails"></td></tr>
                                            <tr><th class="text-muted">Bed #:</th><td id="checkoutBedNumber"></td></tr>
                                            <tr><th class="text-muted">Check-in:</th><td id="checkoutCheckIn"></td></tr>
                                        </tbody></table>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <div class="row">
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label">Check-out Date & Time *</label>
                                    <input type="datetime-local" class="form-control" id="checkoutDateTime" name="checkout_date" required>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <div class="mb-3">
                                    <label class="form-label">Daily Charge</label>
                                    <div class="input-group"><span class="input-group-text">₹</span><input type="text" class="form-control" id="dailyCharge" readonly></div>
                                </div>
                            </div>
                        </div>
                        <div class="card mb-3">
                            <div class="card-header bg-light"><h6 class="mb-0"><i class="fas fa-calculator me-2"></i>Billing Details</h6></div>
                            <div class="card-body">
                                <div class="row">
                                    <div class="col-md-6">
                                        <div class="mb-3">
                                            <label class="form-label">Discount %</label>
                                            <div class="input-group"><input type="number" class="form-control" id="discountPercent" name="discount_percent" value="0" min="0" max="100" step="0.01"><span class="input-group-text">%</span></div>
                                        </div>
                                    </div>
                                    <div class="col-md-6">
                                        <div class="mb-3">
                                            <label class="form-label">Tax %</label>
                                            <div class="input-group"><input type="number" class="form-control" id="taxPercent" name="tax_percent" value="18" min="0" max="100" step="0.01"><span class="input-group-text">%</span></div>
                                        </div>
                                    </div>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label">Payment Method *</label>
                                    <select class="form-select" id="paymentMethodCheckout" name="payment_method" required>
                                        <option value="CASH">Cash</option><option value="CARD">Credit/Debit Card</option>
                                        <option value="UPI">UPI</option><option value="NET_BANKING">Net Banking</option>
                                        <option value="INSURANCE">Insurance</option><option value="OTHER">Other</option>
                                    </select>
                                </div>
                                <table class="table table-sm"><tbody>
                                    <tr><th>Total Days:</th><td id="totalDays">0</td></tr>
                                    <tr><th>Subtotal:</th><td id="subtotal">₹0.00</td></tr>
                                    <tr><th>Discount (<span id="discountDisplay">0%</span>):</th><td id="discountAmount" class="text-success">-₹0.00</td></tr>
                                    <tr><th>Tax (<span id="taxDisplay">18%</span>):</th><td id="taxAmount">₹0.00</td></tr>
                                    <tr class="table-primary fw-bold"><th>Total Amount:</th><td id="totalAmount">₹0.00</td></tr>
                                </tbody></table>
                            </div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Notes (Optional)</label>
                            <textarea class="form-control" id="checkoutNotes" name="notes" rows="2"></textarea>
                        </div>
                        <div id="checkoutOnlinePayment" style="display:none;">
                            <div class="alert alert-info"><h6><i class="fas fa-info-circle me-2"></i>Online Payment</h6><p class="mb-0">Click below to process payment via Razorpay</p></div>
                            <button type="button" class="razorpay-button" onclick="payCheckoutWithRazorpay()"><i class="fas fa-credit-card me-2"></i>Pay with Razorpay</button>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                        <button type="submit" class="btn btn-primary" id="checkoutSubmitBtn"><i class="fas fa-check me-2"></i> Complete Checkout</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Success Modal -->
    <div class="modal fade" id="successModal" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <div class="modal-header bg-success text-white">
                    <h5 class="modal-title"><i class="fas fa-check-circle me-2"></i>Checkout Successful</h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <div class="text-center mb-4"><i class="fas fa-check-circle fa-4x text-success mb-3"></i><h4 id="successMessage"></h4></div>
                    <div class="card mb-3"><div class="card-body">
                        <div class="row">
                            <div class="col-6"><small class="text-muted">Patient</small><p class="mb-0 fw-bold" id="successPatient"></p></div>
                            <div class="col-6"><small class="text-muted">Room</small><p class="mb-0 fw-bold" id="successRoom"></p></div>
                        </div>
                    </div></div>
                    <div class="alert alert-info">
                        <h6><i class="fas fa-receipt me-2"></i>Bill Generated</h6>
                        <p class="mb-1">Transaction ID: <span id="successTransactionId" class="fw-bold"></span></p>
                        <p class="mb-1">Total: <span id="successTotal" class="fw-bold"></span></p>
                        <p class="mb-0">Payment: <span id="successPaymentMethod" class="fw-bold"></span></p>
                    </div>
                    <div class="d-grid gap-2">
                        <button type="button" class="btn btn-outline-primary" onclick="printReceipt()"><i class="fas fa-print me-2"></i>Print Receipt</button>
                        <button type="button" class="btn btn-primary" data-bs-dismiss="modal" onclick="location.reload()"><i class="fas fa-redo me-2"></i>Return to Dashboard</button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/jquery.dataTables.min.js"></script>
    <script src="https://cdn.datatables.net/1.13.6/js/dataTables.bootstrap5.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <script>
        let selectedRoomId = null, selectedBedNumber = null, selectedRoomNumber = null;
        let selectedRoomType = null, selectedDailyCharge = null;
        let razorpayKeyId = '<%= razorpayKeyId %>';
        let hospitalName = '<%= hospitalName %>';
        let dailyRate = 0, checkInDate = null;

        // ========================================================
        // Custom tab switching (replaces Bootstrap tabs)
        // ========================================================
        function switchTab(tabId, btn) {
            document.querySelectorAll('.tab-pane-content').forEach(p => p.style.display = 'none');
            document.querySelectorAll('.tab-nav-btn').forEach(b => b.classList.remove('active'));
            document.getElementById('tab-' + tabId).style.display = 'block';
            btn.classList.add('active');

            // Re-init DataTable when current bookings tab opened
            if(tabId === 'current' && !$.fn.DataTable.isDataTable('#bookingsTable')) {
                $('#bookingsTable').DataTable({ pageLength: 10, order: [[2,'desc']] });
            }
        }

        $(document).ready(function() {
            $('#patientSelect').select2({ placeholder: "Select a patient", allowClear: true, width: '100%' });

            $('#searchRoom').on('input', filterRooms);
            $('#filterType, #filterStatus').on('change', filterRooms);
            $('#paymentMethodCheckout').on('change', function() {
                $('#checkoutOnlinePayment').toggle($(this).val() === 'UPI');
            });

            $('#bookingForm').on('submit', function(e) {
                if(!selectedRoomId) { e.preventDefault(); showAlert('Please select a room and bed first', 'warning'); return; }
                if(!$('#patientSelect').val()) { e.preventDefault(); showAlert('Please select a patient', 'warning'); return; }
                if($('#paymentMethod').val() === 'online') { e.preventDefault(); showAlert('Please complete online payment first', 'warning'); return; }
                if(!confirm('Confirm this booking with cash payment?')) e.preventDefault();
            });

            generateQRCode('havocmares@okhdfcbank', selectedDailyCharge || 1000);
        });

        function selectBed(element, roomId, bedNumber, roomNumber, roomType, dailyCharge) {
            $('.bed').removeClass('bed-selected');
            selectedRoomId = roomId; selectedBedNumber = bedNumber;
            selectedRoomNumber = roomNumber; selectedRoomType = roomType; selectedDailyCharge = dailyCharge;
            $(element).addClass('bed-selected');
            $('#bookingRoomId').val(roomId); $('#bookingBedNumber').val(bedNumber); $('#bookingDailyCharge').val(dailyCharge);
            $('#selectedRoom').val(roomNumber + ' (' + roomType + ')');
            $('#selectedBed').val('Bed ' + bedNumber);
            $('#dailyChargeDisplay').val('₹' + parseFloat(dailyCharge).toFixed(2) + ' per day');
            generateQRCode('havocmares@okhdfcbank', parseFloat(dailyCharge));
            $('#bookBtn').prop('disabled', false);
            $('html,body').animate({ scrollTop: $("#bookingForm").offset().top - 100 }, 500);
        }

        function selectPaymentMethod(method) {
            $('.payment-method-card').removeClass('selected');
            event.currentTarget.classList.add('selected');
            $('#paymentMethod').val(method);
            if(method === 'online') { $('#onlinePaymentSection').slideDown(); generateQRCode('havocmares@okhdfcbank', parseFloat(selectedDailyCharge || 1000)); }
            else $('#onlinePaymentSection').slideUp();
        }

        function generateQRCode(upiId, amount) {
            $('#qrcode').empty();
            let upiUrl = 'upi://pay?pa=' + upiId + '&pn=' + encodeURIComponent(hospitalName) + '&am=' + amount + '&cu=INR';
            new QRCode(document.getElementById("qrcode"), { text: upiUrl, width: 200, height: 200, colorDark: "#000000", colorLight: "#ffffff", correctLevel: QRCode.CorrectLevel.H });
        }

        function copyUPI() {
            navigator.clipboard.writeText('havocmares@okhdfcbank')
                .then(() => showAlert('UPI ID copied to clipboard', 'success'))
                .catch(() => showAlert('Failed to copy UPI ID', 'danger'));
        }

        function payWithRazorpay() {
            let amount = parseFloat(selectedDailyCharge) * 100;
            if(!selectedRoomId) { showAlert('Please select a room and bed first', 'warning'); return; }
            let options = {
                key: razorpayKeyId, amount: amount, currency: "INR", name: hospitalName,
                description: "Room Booking Payment",
                handler: function(response) {
                    $('#paymentStatus').removeClass('failed pending').addClass('success');
                    $('#paymentStatusMessage').text('Payment successful! ID: ' + response.razorpay_payment_id);
                    window.lastPaymentResponse = response;
                },
                prefill: { name: $('#patientSelect option:selected').text().split('(')[0].trim() },
                theme: { color: "#2e7d32" },
                modal: { ondismiss: function() { showAlert('Payment cancelled', 'warning'); } }
            };
            let patientUpiId = $('#patientUpiId').val();
            if(patientUpiId) options.prefill.vpa = patientUpiId;
            new Razorpay(options).open();
        }

        function payCheckoutWithRazorpay() {
            let amount = parseFloat($('#totalAmount').text().replace('₹','')) * 100;
            let options = {
                key: razorpayKeyId, amount: amount, currency: "INR", name: hospitalName, description: "Hospital Bill Payment",
                handler: function(response) {
                    showAlert('Payment successful! ID: ' + response.razorpay_payment_id, 'success');
                    $('#paymentMethodCheckout').val('UPI');
                    $('#checkoutOnlinePayment').hide();
                    $('#checkoutSubmitBtn').prop('disabled', false);
                },
                prefill: { name: $('#checkoutPatientName').text() },
                theme: { color: "#2e7d32" }
            };
            new Razorpay(options).open();
        }

        function markForCleaning(allocationId) {
            if(confirm('Mark this room for cleaning?')) {
                $.post('MarkCleaningServlet', { id: allocationId }, function() {
                    showAlert('Room marked for cleaning', 'success');
                    setTimeout(() => location.reload(), 1500);
                }).fail(() => showAlert('Failed to update status', 'danger'));
            }
        }

        function markAsOccupied(allocationId) {
            if(confirm('Mark this room as occupied again?')) {
                $.post('MarkOccupiedServlet', { id: allocationId }, function() {
                    showAlert('Room marked as occupied', 'success');
                    setTimeout(() => location.reload(), 1500);
                }).fail(() => showAlert('Failed to update status', 'danger'));
            }
        }

        function filterRooms() {
            var searchText = $('#searchRoom').val().toLowerCase();
            var filterType = $('#filterType').val();
            var filterStatus = $('#filterStatus').val();
            $('#availabilityGrid .card').each(function() {
                var roomNumber = $(this).data('room-number').toLowerCase();
                var roomType = $(this).data('room-type');
                var floor = $(this).data('floor').toString().toLowerCase();
                var status = $(this).data('status');
                var show = true;
                if(searchText && roomNumber.indexOf(searchText) === -1 && roomType.toLowerCase().indexOf(searchText) === -1 && floor.indexOf(searchText) === -1) show = false;
                if(filterType !== 'all' && roomType !== filterType) show = false;
                if(filterStatus !== 'all' && status !== filterStatus) show = false;
                $(this).parent().toggle(show);
            });
        }

        function openCheckoutModal(allocationId, patientName) {
            $('#checkoutForm')[0].reset();
            $('#taxPercent').val(18);
            $('#checkoutAllocationId').val(allocationId);
            const now = new Date();
            now.setMinutes(now.getMinutes() - now.getTimezoneOffset());
            $('#checkoutDateTime').val(now.toISOString().slice(0,16));
            loadBookingDetails(allocationId);
            new bootstrap.Modal(document.getElementById('checkoutModal')).show();
        }

        function loadBookingDetails(allocationId) {
            $.ajax({
                url: 'GetBookingDetailsServlet', type: 'GET', data: { id: allocationId }, dataType: 'json',
                success: function(r) {
                    if(r.success) {
                        $('#checkoutPatientName').text(r.patient_name);
                        $('#checkoutPatientAgeGender').text(r.age + ' yrs, ' + r.gender);
                        $('#checkoutPatientContact').text(r.contact);
                        $('#checkoutRoomDetails').text(r.room_number + ' (' + r.room_type + ')');
                        $('#checkoutBedNumber').text(r.bed_number);
                        $('#checkoutCheckIn').text(formatDateTime(new Date(r.assigned_at)));
                        dailyRate = r.charge_per_day;
                        checkInDate = new Date(r.assigned_at);
                        $('#dailyCharge').val(dailyRate.toFixed(2));
                        calculateBilling();
                    } else showAlert('Error loading details: ' + r.message, 'danger');
                },
                error: function() { showAlert('Failed to load booking details', 'danger'); }
            });
        }

        function calculateBilling() {
            const checkoutDateTime = $('#checkoutDateTime').val();
            if(!checkoutDateTime) return;
            const checkOutDate = new Date(checkoutDateTime + ':00');
            const diffHours = Math.abs(checkOutDate - checkInDate) / (1000*60*60);
            const totalDays = Math.ceil(diffHours / 24);
            const subtotal = dailyRate * totalDays;
            const discountPercent = parseFloat($('#discountPercent').val()) || 0;
            const discountAmount = subtotal * (discountPercent / 100);
            const taxableAmount = subtotal - discountAmount;
            const taxPercent = parseFloat($('#taxPercent').val()) || 18;
            const taxAmount = taxableAmount * (taxPercent / 100);
            const totalAmount = taxableAmount + taxAmount;
            $('#totalDays').text(totalDays + ' day' + (totalDays !== 1 ? 's' : ''));
            $('#subtotal').text('₹' + subtotal.toFixed(2));
            $('#discountDisplay').text(discountPercent + '%');
            $('#discountAmount').text('-₹' + discountAmount.toFixed(2));
            $('#taxDisplay').text(taxPercent + '%');
            $('#taxAmount').text('₹' + taxAmount.toFixed(2));
            $('#totalAmount').text('₹' + totalAmount.toFixed(2));
        }

        function formatDateTime(date) {
            return date.toLocaleDateString('en-IN', { day:'2-digit', month:'short', year:'numeric', hour:'2-digit', minute:'2-digit' });
        }

        $('#checkoutDateTime, #discountPercent, #taxPercent').on('input change', calculateBilling);

        $('#checkoutForm').on('submit', function(e) {
            e.preventDefault();
            if(!$('#checkoutDateTime').val()) { showAlert('Please select checkout date and time', 'warning'); return; }
            const checkOutDate = new Date($('#checkoutDateTime').val() + ':00');
            if(checkOutDate < checkInDate) { showAlert('Check-out time cannot be before check-in time', 'warning'); return; }
            if(!$('#paymentMethodCheckout').val()) { showAlert('Please select payment method', 'warning'); return; }
            if(!confirm('Complete checkout and generate bill?')) return;
            $.ajax({
                url: 'CheckoutServlet', type: 'POST', data: $(this).serialize(), dataType: 'json',
                success: function(r) {
                    if(r.success) {
                        $('#successMessage').text('Checkout completed successfully!');
                        $('#successPatient').text(r.patient_name);
                        $('#successRoom').text(r.room_number + ' (' + r.room_type + ')');
                        $('#successTransactionId').text(r.transaction_id);
                        $('#successTotal').text('₹' + parseFloat(r.total_amount).toFixed(2));
                        $('#successPaymentMethod').text(r.payment_method);
                        window.lastCheckoutResponse = r;
                        bootstrap.Modal.getInstance(document.getElementById('checkoutModal')).hide();
                        setTimeout(() => new bootstrap.Modal(document.getElementById('successModal')).show(), 300);
                    } else showAlert('Checkout failed: ' + r.message, 'danger');
                },
                error: function() { showAlert('Failed to process checkout', 'danger'); }
            });
        });

        function printReceipt() {
            const r = window.lastCheckoutResponse;
            if(!r) return;
            const pw = window.open('', '_blank');
            pw.document.write('<!DOCTYPE html><html><head><title>Receipt</title><style>body{font-family:Arial,sans-serif;padding:20px}.header{text-align:center;margin-bottom:30px}.table{width:100%;border-collapse:collapse}.table th,.table td{padding:8px;text-align:left;border-bottom:1px solid #ddd}.total{font-weight:bold;font-size:1.2em}</style></head><body>');
            pw.document.write('<div class="header"><h2>' + hospitalName + '</h2><h3>Room Booking Receipt</h3><p>Date: ' + new Date().toLocaleDateString() + '</p></div>');
            pw.document.write('<p><strong>Patient:</strong> ' + r.patient_name + '</p><p><strong>Room:</strong> ' + r.room_number + '</p><p><strong>Transaction ID:</strong> ' + r.transaction_id + '</p>');
            pw.document.write('<table class="table"><tr><th>Description</th><th>Amount</th></tr><tr><td>Room Charges</td><td>₹' + parseFloat(r.total_amount).toFixed(2) + '</td></tr><tr><td>Payment Method</td><td>' + r.payment_method + '</td></tr><tr class="total"><td>Total</td><td>₹' + parseFloat(r.total_amount).toFixed(2) + '</td></tr></table></body></html>');
            pw.document.close();
            pw.print();
        }

        function showAlert(message, type) {
            let iconClass = type === 'success' ? 'check-circle' : type === 'warning' ? 'exclamation-triangle' : 'exclamation-circle';
            const alert = document.createElement('div');
            alert.className = 'alert alert-' + type + ' alert-dismissible fade show';
            alert.innerHTML = '<i class="fas fa-' + iconClass + ' me-2"></i>' + message + '<button type="button" class="btn-close" data-bs-dismiss="alert"></button>';
            document.querySelector('.main-content').insertBefore(alert, document.querySelector('.stats-grid'));
            setTimeout(() => alert.remove(), 5000);
        }

        function toggleSidebar() { document.getElementById('sidebar').classList.toggle('show'); }

        $(document).keydown(function(e) {
            if(e.keyCode === 27) {
                $('.bed').removeClass('bed-selected');
                selectedRoomId = null; selectedBedNumber = null;
                $('#bookingRoomId,#bookingBedNumber,#bookingDailyCharge,#selectedRoom,#selectedBed,#dailyChargeDisplay').val('');
                $('#bookBtn').prop('disabled', true);
            }
        });
    </script>
</body>
</html>