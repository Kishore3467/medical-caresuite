<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page isELIgnored="true" %>

<%
Integer userId = (Integer) session.getAttribute("userId");
String role = (String) session.getAttribute("role");
Integer hospitalId = (Integer) session.getAttribute("hospitalId");
Integer pharmacyId = (Integer) session.getAttribute("pharmacyId");
String name = (String) session.getAttribute("name");
String pharmacyName = (String) session.getAttribute("pharmacyName");

if (userId == null || role == null || !"pharmacy_biller".equals(role)) {
    response.sendRedirect("login.jsp?error=unauthorized");
    return;
}

Connection conn = null;
PreparedStatement pstmt = null;
ResultSet rs = null;

// Report parameters
String reportType = request.getParameter("report_type") != null ? 
                    request.getParameter("report_type") : "daily";
String startDate = request.getParameter("start_date");
String endDate = request.getParameter("end_date");

// Default to current month if no dates provided
Calendar cal = Calendar.getInstance();
SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");
if (startDate == null) {
    cal.set(Calendar.DAY_OF_MONTH, 1);
    startDate = dateFormat.format(cal.getTime());
}
if (endDate == null) {
    cal.setTime(new java.util.Date());
    endDate = dateFormat.format(cal.getTime());
}

// Data collections for reports
Map<String, Object> summaryStats = new HashMap<>();
List<Map<String, Object>> salesData = new ArrayList<>();
List<Map<String, Object>> topMedicines = new ArrayList<>();
List<Map<String, Object>> paymentMethods = new ArrayList<>();
List<Map<String, Object>> dailySales = new ArrayList<>();
List<Map<String, Object>> prescriptionVsWalkin = new ArrayList<>();

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true", 
        "fmfadmin", 
        "@Azure#2025Db!"
    );
    
    // 1. SUMMARY STATISTICS
    String summaryQuery =
    "SELECT " +
    "  COUNT(DISTINCT pb.bill_id) AS total_transactions, " +
    "  SUM(DISTINCT pb.total_amount) AS total_revenue, " +
    "  AVG(DISTINCT pb.total_amount) AS avg_transaction_value, " +
    "  COUNT(pbi.id) AS total_items_sold, " +
    "  COUNT(DISTINCT pbi.batch_no) AS unique_medicines_sold, " +
    "  MAX(pb.total_amount) AS highest_bill_amount, " +
    "  MIN(pb.total_amount) AS lowest_bill_amount " +
    "FROM pharmacy_bills pb " +
    "LEFT JOIN pharmacy_bill_items pbi " +
    "       ON pb.bill_id = pbi.bill_id " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ?";

    pstmt = conn.prepareStatement(summaryQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    if (rs.next()) {
        summaryStats.put("total_transactions", rs.getInt("total_transactions"));
        summaryStats.put("total_revenue", rs.getObject("total_revenue") != null ? 
                        rs.getBigDecimal("total_revenue").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
        summaryStats.put("avg_transaction_value", rs.getObject("avg_transaction_value") != null ? 
                        rs.getBigDecimal("avg_transaction_value").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
        summaryStats.put("total_items_sold", rs.getInt("total_items_sold"));
        summaryStats.put("unique_medicines_sold", rs.getInt("unique_medicines_sold"));
        summaryStats.put("highest_bill_amount", rs.getObject("highest_bill_amount") != null ? 
                        rs.getBigDecimal("highest_bill_amount").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
        summaryStats.put("lowest_bill_amount", rs.getObject("lowest_bill_amount") != null ? 
                        rs.getBigDecimal("lowest_bill_amount").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
    }
    rs.close();
    pstmt.close();
    
    // 2. PAYMENT METHODS DISTRIBUTION
    String paymentQuery = 
    "SELECT " +
    "  pb.payment_mode, " +
    "  COUNT(pb.bill_id) AS bills_count, " +
    "  SUM(pb.total_amount) AS total_amount " +
    "FROM pharmacy_bills pb " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ? " +
    "GROUP BY pb.payment_mode " +
    "ORDER BY total_amount DESC";

    pstmt = conn.prepareStatement(paymentQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> payment = new HashMap<>();
        payment.put("mode", rs.getString("payment_mode") != null ? rs.getString("payment_mode") : "Cash");
        payment.put("count", rs.getInt("bills_count"));
        payment.put("amount", rs.getBigDecimal("total_amount").setScale(2, BigDecimal.ROUND_HALF_UP));
        paymentMethods.add(payment);
    }
    rs.close();
    pstmt.close();
    
    // 3. TOP SELLING MEDICINES
    String topMedQuery = 
        "SELECT " +
        "  pbi.batch_no, " +
        "  m.medicine_name, " +
        "  m.category, " +
        "  SUM(pbi.quantity) as total_quantity, " +
        "  SUM(pbi.quantity * pbi.price) as revenue, " +
        "  COUNT(DISTINCT pb.bill_id) as bills_appeared_in " +
        "FROM pharmacy_bill_items pbi " +
        "JOIN pharmacy_bills pb ON pbi.bill_id = pb.bill_id " +
        "JOIN medicines m ON pbi.medicine_id = m.medicine_id " +
        "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
        "  AND pb.pharmacy_id = ? " +
        "GROUP BY pbi.batch_no, m.medicine_name, m.category " +
        "ORDER BY revenue DESC " +
        "LIMIT 10";
    
    pstmt = conn.prepareStatement(topMedQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> medicine = new HashMap<>();
        medicine.put("medicine_name", rs.getString("medicine_name"));
        medicine.put("batch_no", rs.getString("batch_no"));
        medicine.put("quantity", rs.getInt("total_quantity"));
        medicine.put("revenue", rs.getBigDecimal("revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
        medicine.put("bills", rs.getInt("bills_appeared_in"));
        medicine.put("category", rs.getString("category") != null ? rs.getString("category") : "General");
        topMedicines.add(medicine);
    }
    rs.close();
    pstmt.close();
    
    // 4. DAILY SALES TREND
    String dailyQuery =
    "SELECT " +
    "  DATE(pb.bill_date) AS sale_date, " +
    "  COUNT(DISTINCT pb.bill_id) AS bills_count, " +
    "  SUM(DISTINCT pb.total_amount) AS daily_revenue, " +
    "  COUNT(pbi.id) AS items_sold " +
    "FROM pharmacy_bills pb " +
    "LEFT JOIN pharmacy_bill_items pbi " +
    "       ON pb.bill_id = pbi.bill_id " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ? " +
    "GROUP BY DATE(pb.bill_date) " +
    "ORDER BY sale_date";
    
    pstmt = conn.prepareStatement(dailyQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    SimpleDateFormat displayFormat = new SimpleDateFormat("MMM dd");
    
    while (rs.next()) {
        Map<String, Object> daily = new HashMap<>();
        java.util.Date saleDate = rs.getDate("sale_date");
        daily.put("date", displayFormat.format(saleDate));
        daily.put("date_full", rs.getString("sale_date"));
        daily.put("bills", rs.getInt("bills_count"));
        daily.put("revenue", rs.getBigDecimal("daily_revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
        daily.put("items", rs.getInt("items_sold"));
        dailySales.add(daily);
    }
    rs.close();
    pstmt.close();
    
    // 5. PRESCRIPTION VS WALK-IN SALES
    String saleTypeQuery =
    "SELECT " +
    "  CASE " +
    "    WHEN pb.prescription_id IS NULL OR pb.prescription_id = 0 THEN 'Walk-in Sale' " +
    "    ELSE 'Prescription Sale' " +
    "  END AS sale_type, " +
    "  COUNT(pb.bill_id) AS bills_count, " +
    "  SUM(pb.total_amount) AS total_revenue, " +
    "  AVG(pb.total_amount) AS avg_bill_value " +
    "FROM pharmacy_bills pb " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ? " +
    "GROUP BY sale_type";

    pstmt = conn.prepareStatement(saleTypeQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    while (rs.next()) {
        Map<String, Object> saleType = new HashMap<>();
        saleType.put("type", rs.getString("sale_type"));
        saleType.put("count", rs.getInt("bills_count"));
        saleType.put("revenue", rs.getBigDecimal("total_revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
        saleType.put("avg_value", rs.getBigDecimal("avg_bill_value").setScale(2, BigDecimal.ROUND_HALF_UP));
        prescriptionVsWalkin.add(saleType);
    }
    rs.close();
    pstmt.close();
    
    // 6. HOURLY SALES DISTRIBUTION
    String hourlyQuery =
    "SELECT " +
    "  HOUR(pb.bill_date) AS hour_of_day, " +
    "  COUNT(pb.bill_id) AS bills_count, " +
    "  SUM(pb.total_amount) AS hourly_revenue " +
    "FROM pharmacy_bills pb " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ? " +
    "GROUP BY HOUR(pb.bill_date) " +
    "ORDER BY hour_of_day";

    pstmt = conn.prepareStatement(hourlyQuery);
    pstmt.setString(1, startDate);
    pstmt.setString(2, endDate);
    pstmt.setInt(3, pharmacyId);
    rs = pstmt.executeQuery();
    
    List<Map<String, Object>> hourlySales = new ArrayList<>();
    while (rs.next()) {
        Map<String, Object> hourly = new HashMap<>();
        int hour = rs.getInt("hour_of_day");
        hourly.put("hour", hour + ":00");
        hourly.put("hour_num", hour);
        hourly.put("bills", rs.getInt("bills_count"));
        hourly.put("revenue", rs.getBigDecimal("hourly_revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
        hourlySales.add(hourly);
    }
    request.setAttribute("hourlySales", hourlySales);
    
} catch (Exception e) {
    e.printStackTrace();
    request.setAttribute("error", "Database error: " + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception e) {}
    try { if (pstmt != null) pstmt.close(); } catch (Exception e) {}
    try { if (conn != null) conn.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Billing Reports | CareSuite Analytics</title>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <!-- SheetJS for Excel Export -->
    <script src="https://cdn.sheetjs.com/xlsx-0.20.2/package/dist/xlsx.full.min.js"></script>
    
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Poppins', sans-serif;
        }

        :root {
            --primary: #2e7d32;
            --primary-dark: #2e7d32;
            --primary-light: #d1fae5;
            --secondary: #3b82f6;
            --light-bg: #f8fafc;
            --white: #ffffff;
            --dark: #1f2937;
            --gray: #6b7280;
            --light-gray: #e5e7eb;
            --danger: #ef4444;
            --warning: #f59e0b;
            --success: #10b981;
            --sidebar-width: 260px;
            --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
            --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
            --radius: 8px;
            --transition: all 0.3s ease;
        }

        body {
            background-color: var(--light-bg);
            color: var(--dark);
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Green Theme */
        .sidebar {
            width: 260px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary) 100%);
            color: white;
            padding: 2rem 0;
            position: fixed;
            height: 100vh;
            z-index: 1000;
            box-shadow: var(--shadow-lg);
            transition: var(--transition);
        }

        .sidebar-header {
            padding: 0 2rem 2rem;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            font-weight: 700;
            font-size: 1.5rem;
        }

        .brand-icon {
            background: rgba(255, 255, 255, 0.25);
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            backdrop-filter: blur(10px);
        }

        .biller-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .biller-avatar {
            width: 100px;
            height: 100px;
            border-radius: 50%;
            background: linear-gradient(135deg, rgba(255, 255, 255, 0.25), rgba(255, 255, 255, 0.15));
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2.5rem;
            margin: 0 auto 1.5rem;
            border: 4px solid rgba(255, 255, 255, 0.3);
            backdrop-filter: blur(10px);
            box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
        }

        .nav-menu {
            list-style: none;
            padding: 1rem 0;
        }

        .nav-item {
            margin-bottom: 0.5rem;
        }

        .nav-link {
            display: flex;
            align-items: center;
            gap: 15px;
            padding: 1rem 2rem;
            color: rgba(255, 255, 255, 0.9);
            text-decoration: none;
            border-radius: 12px;
            margin: 0 1rem;
            transition: var(--transition);
            position: relative;
            overflow: hidden;
        }

        .nav-link:hover {
            background: rgba(255, 255, 255, 0.15);
            color: white;
            transform: translateX(5px);
        }

        .nav-link.active {
            background: rgba(255, 255, 255, 0.2);
            color: white;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
        }

        .nav-link.active::before {
            content: '';
            position: absolute;
            left: 0;
            top: 0;
            height: 100%;
            width: 4px;
            background: white;
            border-radius: 0 4px 4px 0;
        }

        .nav-icon {
            width: 24px;
            text-align: center;
            font-size: 1.1rem;
        }

        /* Main Content */
        .main-content {
            flex: 1;
            margin-left: var(--sidebar-width);
            transition: margin-left 0.3s ease;
        }

        /* Top Header */
        .top-header {
            background: var(--white);
            padding: 15px 30px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.05);
            display: flex;
            justify-content: space-between;
            align-items: center;
            position: sticky;
            top: 0;
            z-index: 100;
            flex-wrap: wrap;
            gap: 15px;
        }

        .page-title h1 {
            font-size: 24px;
            font-weight: 600;
            color: var(--dark);
        }

        .page-title p {
            font-size: 14px;
            color: var(--gray);
            margin-top: 5px;
        }

        .header-actions {
            display: flex;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
        }

        .notification-icon {
            position: relative;
            color: var(--gray);
            font-size: 20px;
            cursor: pointer;
        }

        .notification-badge {
            position: absolute;
            top: -5px;
            right: -5px;
            background: var(--danger);
            color: white;
            font-size: 10px;
            width: 18px;
            height: 18px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .current-time {
            font-size: 14px;
            color: var(--gray);
            padding: 8px 15px;
            background: var(--light-bg);
            border-radius: 20px;
        }

        /* Main Container */
        .container {
            padding: 25px;
        }

        /* Menu Toggle Button */
        .menu-toggle {
            background: none;
            border: none;
            font-size: 24px;
            color: var(--dark);
            cursor: pointer;
            display: none;
            margin-right: 15px;
        }

        /* Report Period Display */
        .period-display {
            background: linear-gradient(135deg, var(--primary-light), #e0f2fe);
            padding: 1rem 1.5rem;
            border-radius: var(--radius);
            margin-bottom: 1.5rem;
            border-left: 4px solid var(--primary);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
        }

        .period-display h5 {
            color: var(--primary-dark);
            margin-bottom: 0;
            font-size: 1rem;
            font-weight: 600;
        }

        .period-display .badge {
            background: var(--primary);
            color: white;
            padding: 0.5rem 1.5rem;
            border-radius: 20px;
            font-size: 0.9rem;
            font-weight: 500;
        }

        /* Filters Container - Responsive Fix */
        .filters-container {
            background: var(--white);
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--light-gray);
        }

        .filters-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1rem;
            align-items: end;
        }

        .filter-group {
            display: flex;
            flex-direction: column;
            gap: 0.5rem;
        }

        .filter-label {
            font-size: 0.875rem;
            font-weight: 600;
            color: var(--dark);
        }

        .filter-group select,
        .filter-group input {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--light-gray);
            border-radius: 10px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: var(--white);
        }

        .filter-group select:focus,
        .filter-group input:focus {
            outline: none;
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(46, 125, 50, 0.15);
        }

        .filter-actions {
            display: flex;
            gap: 0.75rem;
            flex-wrap: wrap;
        }

        /* Buttons */
        .btn {
            padding: 0.75rem 1.25rem;
            border-radius: 10px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            font-size: 0.9rem;
            cursor: pointer;
            text-decoration: none;
            white-space: nowrap;
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: white;
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(46, 125, 50, 0.3);
        }

        .btn-secondary {
            background: var(--white);
            color: var(--dark);
            border: 2px solid var(--light-gray);
        }

        .btn-secondary:hover {
            background: var(--light-bg);
            border-color: var(--primary);
        }

        .btn-success {
            background: linear-gradient(135deg, var(--success), #0c7c24);
            color: white;
        }

        .btn-excel {
            background: linear-gradient(135deg, #1e7e34, #0c5c24);
            color: white;
        }

        .btn-excel:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(30, 126, 52, 0.3);
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: var(--white);
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border-top: 6px solid;
            transition: var(--transition);
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: var(--shadow-lg);
        }

        .stat-card.revenue { border-top-color: var(--primary); }
        .stat-card.transactions { border-top-color: var(--secondary); }
        .stat-card.items { border-top-color: #2196f3; }
        .stat-card.avg { border-top-color: var(--warning); }

        .stat-icon {
            width: 48px;
            height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.25rem;
            margin-bottom: 1rem;
        }

        .stat-card.revenue .stat-icon { background: var(--primary-light); color: var(--primary); }
        .stat-card.transactions .stat-icon { background: #D1FAE5; color: var(--success); }
        .stat-card.items .stat-icon { background: #E3F2FD; color: #2196f3; }
        .stat-card.avg .stat-icon { background: #FFF3E0; color: var(--warning); }

        .stat-number {
            font-size: 1.75rem;
            font-weight: 800;
            color: var(--dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--gray);
            font-weight: 500;
        }

        /* Charts Grid */
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .chart-card {
            background: var(--white);
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--light-gray);
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
            padding-bottom: 0.75rem;
            border-bottom: 2px solid var(--primary-light);
        }

        .chart-title {
            font-size: 1.1rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
        }

        .chart-container {
            position: relative;
            height: 280px;
        }

        /* Table Container */
        .table-container {
            background: var(--white);
            border-radius: var(--radius);
            box-shadow: var(--shadow);
            overflow: hidden;
            border: 1px solid var(--light-gray);
            margin-bottom: 2rem;
        }

        .table-header {
            padding: 1.25rem 1.5rem;
            border-bottom: 1px solid var(--light-gray);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--light-bg);
            flex-wrap: wrap;
            gap: 1rem;
        }

        .table-header h3 {
            font-size: 1.1rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .table-responsive {
            overflow-x: auto;
        }

        .data-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 500px;
        }

        .data-table thead {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .data-table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--primary);
        }

        .data-table td {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--light-gray);
            vertical-align: middle;
            font-size: 0.9rem;
        }

        .data-table tbody tr {
            transition: var(--transition);
        }

        .data-table tbody tr:hover {
            background: var(--primary-light);
        }

        /* Badges */
        .badge {
            padding: 0.4rem 0.8rem;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.75rem;
            display: inline-block;
        }

        .badge-success {
            background: #E8F5E9;
            color: var(--success);
        }

        .badge-primary {
            background: var(--primary-light);
            color: var(--primary);
        }

        .badge-warning {
            background: #FFF3E0;
            color: var(--warning);
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: var(--gray);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 1rem;
            color: var(--light-gray);
        }

        .empty-state h5 {
            font-size: 1.1rem;
            color: var(--dark);
            margin-bottom: 0.5rem;
        }

        /* Alert */
        .alert {
            padding: 12px 20px;
            border-radius: 8px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .alert-danger {
            background: #fee2e2;
            color: #991b1b;
            border: 1px solid #fecaca;
        }

        .alert-success {
            background: #d1fae5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }

        /* Toast Notification */
        .toast-notification {
            position: fixed;
            bottom: 20px;
            right: 20px;
            background: var(--success);
            color: white;
            padding: 12px 20px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            gap: 10px;
            z-index: 1000;
            animation: slideIn 0.3s ease;
            box-shadow: 0 4px 12px rgba(0,0,0,0.15);
        }

        @keyframes slideIn {
            from {
                transform: translateX(100%);
                opacity: 0;
            }
            to {
                transform: translateX(0);
                opacity: 1;
            }
        }

        /* Responsive Design */
        @media (max-width: 1200px) {
            .charts-grid {
                grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
            }
        }

        @media (max-width: 992px) {
            .sidebar {
                transform: translateX(-100%);
                width: 280px;
            }
            
            .sidebar.active {
                transform: translateX(0);
            }
            
            .main-content {
                margin-left: 0;
            }
            
            .menu-toggle {
                display: block;
            }
        }

        @media (max-width: 768px) {
            .container {
                padding: 15px;
            }
            
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
                gap: 1rem;
            }
            
            .charts-grid {
                grid-template-columns: 1fr;
            }
            
            .filters-grid {
                grid-template-columns: 1fr;
            }
            
            .period-display {
                flex-direction: column;
                text-align: center;
            }
            
            .table-header {
                flex-direction: column;
                gap: 0.75rem;
                text-align: center;
            }
            
            .chart-container {
                height: 220px;
            }
            
            .filter-actions {
                justify-content: stretch;
            }
            
            .filter-actions .btn {
                flex: 1;
            }
        }

        @media (max-width: 480px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .top-header {
                flex-direction: column;
                text-align: center;
            }
            
            .header-actions {
                justify-content: center;
            }
            
            .page-title h1 {
                font-size: 20px;
            }
            
            .stat-number {
                font-size: 1.4rem;
            }
        }

        @media print {
            .sidebar, .top-header, .filters-container, .btn, .menu-toggle, .notification-icon {
                display: none !important;
            }
            .main-content {
                margin-left: 0 !important;
                padding: 0;
            }
            .container {
                padding: 0;
            }
            .stat-card, .chart-card, .table-container {
                break-inside: avoid;
                box-shadow: none;
                border: 1px solid #ddd;
            }
        }
    </style>
</head>
<body>
    <!-- Sidebar -->
    <div class="sidebar" id="sidebar">
        <div class="sidebar-header">
            <div class="brand">
                <div class="brand">
                        <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                <span class="brand-text">CareSuite</span>
            </div>
        </div>
        
        <div class="biller-profile">
            <div class="biller-avatar">
                <i class="fas fa-user-tie"></i>
            </div>
            <h6 class="mb-2 fw-bold"><%= name %></h6>
            <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Pharmacy Biller</p>
            <p class="small mt-2 mb-0 opacity-75">
                <i class="fas fa-pharmacy me-1"></i> <%= pharmacyName != null ? pharmacyName : "Pharmacy" %>
            </p>
        </div>
        
        <ul class="nav-menu">
            <li class="nav-item">
                <a href="biller_dashboard.jsp" class="nav-link">
                    <i class="fas fa-tachometer-alt nav-icon"></i>
                    <span class="nav-text">Dashboard</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="pharmacy_billing.jsp" class="nav-link">
                    <i class="fas fa-pills nav-icon"></i>
                    <span class="nav-text">Prescription Billing</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="pharmacy_billing1.jsp" class="nav-link">
                    <i class="fas fa-warehouse nav-icon"></i>
                    <span class="nav-text">Pharmacy Billing</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="billing_reports.jsp" class="nav-link active">
                    <i class="fas fa-chart-bar nav-icon"></i>
                    <span class="nav-text">Reports</span>
                </a>
            </li>
            <li class="nav-item">
                <a href="biller_profile.jsp" class="nav-link">
                    <i class="fas fa-user-circle nav-icon"></i>
                    <span class="nav-text">Profile</span>
                </a>
            </li>
            <li class="nav-item mt-4 pt-3 border-top border-white-10 mx-3">
                <a href="logout.jsp" class="nav-link">
                    <i class="fas fa-sign-out-alt nav-icon"></i>
                    <span class="nav-text">Logout</span>
                </a>
            </li>
        </ul>
    </div>

    <!-- Main Content -->
    <div class="main-content">
        <!-- Top Header -->
        <div class="top-header">
            <button class="menu-toggle" id="menuToggle">
                <i class="fas fa-bars"></i>
            </button>
            
            <div class="page-title">
                <h1><i class="fas fa-chart-bar me-2 text-primary"></i>Billing Reports</h1>
                <p>Sales analytics and performance metrics</p>
            </div>
            
            <div class="header-actions">
                <div class="notification-icon">
                    <i class="fas fa-bell"></i>
                    <span class="notification-badge">3</span>
                </div>
                <div class="current-time" id="currentTime"></div>
            </div>
        </div>

        <!-- Main Container -->
        <div class="container">
            <% if (request.getAttribute("error") != null) { %>
            <div class="alert alert-danger">
                <i class="fas fa-exclamation-circle"></i>
                <%= request.getAttribute("error") %>
            </div>
            <% } %>

            <!-- Report Period -->
            <div class="period-display">
                <h5><i class="far fa-calendar-alt me-2"></i>Report Period: <%= startDate %> to <%= endDate %></h5>
                <span class="badge badge-primary"><%= reportType.toUpperCase() %> REPORT</span>
            </div>

            <!-- Filters -->
            <div class="filters-container">
                <form method="GET" action="billing_reports.jsp" class="filters-grid" id="reportForm">
                    <div class="filter-group">
                        <label class="filter-label">Start Date</label>
                        <input type="date" name="start_date" value="<%= startDate %>" 
                               class="form-control" max="<%= endDate %>">
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">End Date</label>
                        <input type="date" name="end_date" value="<%= endDate %>" 
                               class="form-control" min="<%= startDate %>">
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">Report Type</label>
                        <select name="report_type" class="form-select">
                            <option value="daily" <%= "daily".equals(reportType) ? "selected" : "" %>>Daily Report</option>
                            <option value="weekly" <%= "weekly".equals(reportType) ? "selected" : "" %>>Weekly Report</option>
                            <option value="monthly" <%= "monthly".equals(reportType) ? "selected" : "" %>>Monthly Report</option>
                        </select>
                    </div>
                    
                    <div class="filter-group">
                        <label class="filter-label">&nbsp;</label>
                        <div class="filter-actions">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-filter"></i> Apply Filters
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="resetFilters()">
                                <i class="fas fa-redo"></i> Reset
                            </button>
                        </div>
                    </div>
                </form>
                
                <!-- Export Buttons Separate Row for better responsiveness -->
                <div style="margin-top: 1rem; display: flex; gap: 0.75rem; justify-content: flex-end; flex-wrap: wrap;">
                    <button type="button" class="btn btn-excel" onclick="exportToExcel()">
                        <i class="fas fa-file-excel"></i> Export to Excel
                    </button>
                    <button type="button" class="btn btn-success" onclick="printReport()">
                        <i class="fas fa-print"></i> Print Report
                    </button>
                </div>
            </div>

            <!-- Summary Statistics -->
            <div class="stats-grid">
                <div class="stat-card revenue">
                    <div class="stat-icon">
                        <i class="fas fa-money-bill-wave"></i>
                    </div>
                    <div class="stat-number">₹<%= summaryStats.get("total_revenue") %></div>
                    <div class="stat-label">Total Revenue</div>
                </div>
                
                <div class="stat-card transactions">
                    <div class="stat-icon">
                        <i class="fas fa-receipt"></i>
                    </div>
                    <div class="stat-number"><%= summaryStats.get("total_transactions") %></div>
                    <div class="stat-label">Transactions</div>
                </div>
                
                <div class="stat-card items">
                    <div class="stat-icon">
                        <i class="fas fa-capsules"></i>
                    </div>
                    <div class="stat-number"><%= summaryStats.get("total_items_sold") %></div>
                    <div class="stat-label">Items Sold</div>
                </div>
                
                <div class="stat-card avg">
                    <div class="stat-icon">
                        <i class="fas fa-calculator"></i>
                    </div>
                    <div class="stat-number">₹<%= summaryStats.get("avg_transaction_value") %></div>
                    <div class="stat-label">Avg Transaction</div>
                </div>
            </div>

            <!-- Charts Section -->
            <div class="charts-grid">
                <!-- Revenue Chart -->
                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title"><i class="fas fa-chart-line text-primary me-2"></i>Sales Trend</h3>
                        <span class="badge badge-success">Daily</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="revenueChart"></canvas>
                    </div>
                </div>

                <!-- Payment Methods Pie Chart -->
                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title"><i class="fas fa-credit-card text-primary me-2"></i>Payment Methods</h3>
                        <span class="badge badge-primary">Distribution</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="paymentChart"></canvas>
                    </div>
                </div>

                <!-- Sale Type Chart -->
                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title"><i class="fas fa-prescription-bottle-alt text-primary me-2"></i>Sale Types</h3>
                        <span class="badge badge-warning">Comparison</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="saleTypeChart"></canvas>
                    </div>
                </div>

                <!-- Hourly Sales Chart -->
                <div class="chart-card">
                    <div class="chart-header">
                        <h3 class="chart-title"><i class="fas fa-clock text-primary me-2"></i>Hourly Sales</h3>
                        <span class="badge badge-success">24 Hours</span>
                    </div>
                    <div class="chart-container">
                        <canvas id="hourlyChart"></canvas>
                    </div>
                </div>
            </div>

            <!-- Top Selling Medicines -->
            <div class="table-container">
                <div class="table-header">
                    <h3><i class="fas fa-medal text-primary me-2"></i>Top Selling Medicines</h3>
                    <span class="text-muted">Top 10 by revenue</span>
                </div>
                <div class="table-responsive">
                    <table class="data-table" id="topMedicinesTable">
                        <thead>
                            <tr>
                                <th>#</th>
                                <th>Medicine Name</th>
                                <th>Batch Number</th>
                                <th>Category</th>
                                <th>Quantity Sold</th>
                                <th>Revenue</th>
                                <th>Bills</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (topMedicines.isEmpty()) { %>
                            <tr>
                                <td colspan="7" class="empty-state">
                                    <i class="fas fa-chart-bar"></i>
                                    <h5>No sales data available</h5>
                                    <p>No medicine sales in the selected period</p>
                                 </div>
                              </div>
                              </tr>
                            <% } else { 
                                int rank = 1;
                                for (Map<String, Object> med : topMedicines) { 
                            %>
                            <tr>
                                <td><span class="badge <%= rank <= 3 ? "badge-warning" : "badge-primary" %>"><%= rank %></span></td>
                                <td><strong><%= med.get("medicine_name") %></strong></td>
                                <td><code><%= med.get("batch_no") %></code></td>
                                <td><span class="badge badge-success"><%= med.get("category") %></span></td>
                                <td><%= med.get("quantity") %> units</td>
                                <td><strong>₹<%= med.get("revenue") %></strong></td>
                                <td><%= med.get("bills") %> bills</td>
                            </tr>
                            <% rank++; } } %>
                        </tbody>
                    </table>
                </div>
            </div>

            <!-- Detailed Sales Data -->
            <div class="table-container">
                <div class="table-header">
                    <h3><i class="fas fa-list-alt text-primary me-2"></i>Detailed Sales Data</h3>
                    <span class="text-muted">Daily breakdown</span>
                </div>
                <div class="table-responsive">
                    <table class="data-table" id="dailySalesTable">
                        <thead>
                            <tr>
                                <th>Date</th>
                                <th>Transactions</th>
                                <th>Items Sold</th>
                                <th>Daily Revenue</th>
                                <th>Avg Bill Value</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (dailySales.isEmpty()) { %>
                            <tr>
                                <td colspan="5" class="empty-state">
                                    <i class="fas fa-calendar-times"></i>
                                    <h5>No sales data available</h5>
                                    <p>No transactions in the selected period</p>
                                 </div>
                              </tr>
                            <% } else { 
                                for (Map<String, Object> daily : dailySales) { 
                                    BigDecimal revenue = (BigDecimal) daily.get("revenue");
                                    int bills = (Integer) daily.get("bills");
                                    BigDecimal avgValue = bills > 0 ? revenue.divide(new BigDecimal(bills), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
                            %>
                            <tr>
                                <td><strong><%= daily.get("date") %></strong></td>
                                <td><%= bills %> bills</td>
                                <td><%= daily.get("items") %> items</td>
                                <td><strong>₹<%= revenue %></strong></td>
                                <td>₹<%= avgValue %></td>
                            </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- Toast Notification Container -->
    <div id="toastContainer"></div>

    <script>
        // Prepare data for charts
        const dailyLabels = [];
        const dailyRevenue = [];
        const dailyItems = [];

        <% for (Map<String, Object> daily : dailySales) { %>
            dailyLabels.push('<%= daily.get("date") %>');
            dailyRevenue.push(<%= ((BigDecimal) daily.get("revenue")).doubleValue() %>);
            dailyItems.push(<%= daily.get("items") %>);
        <% } %>

        const paymentLabels = [];
        const paymentData = [];
        const paymentColors = ['#2e7d32', '#3b82f6', '#f59e0b', '#8bc34a', '#cddc39'];

        <% for (Map<String, Object> payment : paymentMethods) { %>
            paymentLabels.push('<%= payment.get("mode") %>');
            paymentData.push(<%= ((BigDecimal) payment.get("amount")).doubleValue() %>);
        <% } %>

        const saleTypeLabels = [];
        const saleTypeData = [];
        const saleTypeColors = ['#3b82f6', '#f59e0b'];

        <% for (Map<String, Object> saleType : prescriptionVsWalkin) { %>
            saleTypeLabels.push('<%= saleType.get("type") %>');
            saleTypeData.push(<%= ((BigDecimal) saleType.get("revenue")).doubleValue() %>);
        <% } %>

        // Hourly sales data
        const hourlyLabels = [];
        const hourlyData = [];
        
        // Initialize all 24 hours
        for (let i = 0; i < 24; i++) {
            hourlyLabels.push(i + ':00');
            hourlyData.push(0);
        }
        
        // Fill actual data
        <% 
        List<Map<String, Object>> hourlySales = (List<Map<String, Object>>) request.getAttribute("hourlySales");
        if (hourlySales != null) {
            for (Map<String, Object> hourly : hourlySales) { 
                int hour = (Integer) hourly.get("hour_num");
                BigDecimal revenue = (BigDecimal) hourly.get("revenue");
        %>
            hourlyData[<%= hour %>] = <%= revenue.doubleValue() %>;
        <% } } %>

        // Show toast notification
        function showToast(message, type = 'success') {
            const toastContainer = document.getElementById('toastContainer');
            const toast = document.createElement('div');
            toast.className = 'toast-notification';
            toast.style.background = type === 'success' ? '#10b981' : '#ef4444';
            toast.innerHTML = `
                <i class="fas fa-${type === 'success' ? 'check-circle' : 'exclamation-circle'}"></i>
                <span>${message}</span>
            `;
            toastContainer.appendChild(toast);
            
            setTimeout(() => {
                toast.remove();
            }, 3000);
        }

        // Export to Excel function
        function exportToExcel() {
            try {
                // Create workbook
                const wb = XLSX.utils.book_new();
                
                // 1. Summary Sheet
                const summaryData = [
                    ['BILLING REPORT SUMMARY'],
                    ['Generated On:', new Date().toLocaleString()],
                    ['Report Period:', '<%= startDate %> to <%= endDate %>'],
                    ['Report Type:', '<%= reportType.toUpperCase() %>'],
                    ['Pharmacy:', '<%= pharmacyName %>'],
                    [''],
                    ['Metric', 'Value'],
                    ['Total Revenue', '₹<%= summaryStats.get("total_revenue") %>'],
                    ['Total Transactions', '<%= summaryStats.get("total_transactions") %>'],
                    ['Total Items Sold', '<%= summaryStats.get("total_items_sold") %>'],
                    ['Average Transaction Value', '₹<%= summaryStats.get("avg_transaction_value") %>'],
                    ['Unique Medicines Sold', '<%= summaryStats.get("unique_medicines_sold") %>'],
                    ['Highest Bill Amount', '₹<%= summaryStats.get("highest_bill_amount") %>'],
                    ['Lowest Bill Amount', '₹<%= summaryStats.get("lowest_bill_amount") %>']
                ];
                const summarySheet = XLSX.utils.aoa_to_sheet(summaryData);
                XLSX.utils.book_append_sheet(wb, summarySheet, 'Summary');
                
                // 2. Top Medicines Sheet
                const medicinesData = [['Rank', 'Medicine Name', 'Batch Number', 'Category', 'Quantity Sold', 'Revenue (₹)', 'Bills Count']];
                <% 
                int rank = 1;
                for (Map<String, Object> med : topMedicines) { 
                %>
                    medicinesData.push([
                        <%= rank %>,
                        '<%= med.get("medicine_name") %>',
                        '<%= med.get("batch_no") %>',
                        '<%= med.get("category") %>',
                        <%= med.get("quantity") %>,
                        <%= med.get("revenue") %>,
                        <%= med.get("bills") %>
                    ]);
                <% rank++; } %>
                const medicinesSheet = XLSX.utils.aoa_to_sheet(medicinesData);
                XLSX.utils.book_append_sheet(wb, medicinesSheet, 'Top Medicines');
                
                // 3. Daily Sales Sheet
                const dailyData = [['Date', 'Transactions', 'Items Sold', 'Daily Revenue (₹)', 'Avg Bill Value (₹)']];
                <% for (Map<String, Object> daily : dailySales) { 
                    BigDecimal revenue = (BigDecimal) daily.get("revenue");
                    int bills = (Integer) daily.get("bills");
                    BigDecimal avgValue = bills > 0 ? revenue.divide(new BigDecimal(bills), 2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO;
                %>
                    dailyData.push([
                        '<%= daily.get("date_full") %>',
                        <%= bills %>,
                        <%= daily.get("items") %>,
                        <%= revenue %>,
                        <%= avgValue %>
                    ]);
                <% } %>
                const dailySheet = XLSX.utils.aoa_to_sheet(dailyData);
                XLSX.utils.book_append_sheet(wb, dailySheet, 'Daily Sales');
                
                // 4. Payment Methods Sheet
                const paymentData_arr = [['Payment Mode', 'Bills Count', 'Total Amount (₹)']];
                <% for (Map<String, Object> payment : paymentMethods) { %>
                    paymentData_arr.push([
                        '<%= payment.get("mode") %>',
                        <%= payment.get("count") %>,
                        <%= payment.get("amount") %>
                    ]);
                <% } %>
                const paymentSheet = XLSX.utils.aoa_to_sheet(paymentData_arr);
                XLSX.utils.book_append_sheet(wb, paymentSheet, 'Payment Methods');
                
                // 5. Sale Types Sheet
                const saleTypeData_arr = [['Sale Type', 'Bills Count', 'Total Revenue (₹)', 'Avg Bill Value (₹)']];
                <% for (Map<String, Object> saleType : prescriptionVsWalkin) { %>
                    saleTypeData_arr.push([
                        '<%= saleType.get("type") %>',
                        <%= saleType.get("count") %>,
                        <%= saleType.get("revenue") %>,
                        <%= saleType.get("avg_value") %>
                    ]);
                <% } %>
                const saleTypeSheet = XLSX.utils.aoa_to_sheet(saleTypeData_arr);
                XLSX.utils.book_append_sheet(wb, saleTypeSheet, 'Sale Types');
                
                // 6. Hourly Sales Sheet
                const hourlyData_arr = [['Hour of Day', 'Bills Count', 'Hourly Revenue (₹)']];
                <% if (hourlySales != null) {
                    for (Map<String, Object> hourly : hourlySales) { 
                %>
                    hourlyData_arr.push([
                        '<%= hourly.get("hour") %>',
                        <%= hourly.get("bills") %>,
                        <%= hourly.get("revenue") %>
                    ]);
                <% } } %>
                const hourlySheet = XLSX.utils.aoa_to_sheet(hourlyData_arr);
                XLSX.utils.book_append_sheet(wb, hourlySheet, 'Hourly Sales');
                
                // Save the file
                const fileName = `billing_report_<%= startDate %>_to_<%= endDate %>.xlsx`;
                XLSX.writeFile(wb, fileName);
                
                showToast('Report exported successfully as Excel file!', 'success');
                
            } catch (error) {
                console.error('Export error:', error);
                showToast('Error exporting report. Please try again.', 'error');
            }
        }

        // Print report function
        function printReport() {
            window.print();
        }

        // Initialize charts when page loads
        document.addEventListener('DOMContentLoaded', function() {
            // Revenue Chart (Line)
            const revenueCtx = document.getElementById('revenueChart').getContext('2d');
            new Chart(revenueCtx, {
                type: 'line',
                data: {
                    labels: dailyLabels,
                    datasets: [{
                        label: 'Revenue (₹)',
                        data: dailyRevenue,
                        borderColor: '#2e7d32',
                        backgroundColor: 'rgba(46, 125, 50, 0.1)',
                        borderWidth: 3,
                        fill: true,
                        tension: 0.4
                    }, {
                        label: 'Items Sold',
                        data: dailyItems,
                        borderColor: '#3b82f6',
                        backgroundColor: 'rgba(59, 130, 246, 0.1)',
                        borderWidth: 2,
                        fill: true,
                        tension: 0.4,
                        yAxisID: 'y1'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            title: {
                                display: true,
                                text: 'Revenue (₹)'
                            }
                        },
                        y1: {
                            position: 'right',
                            beginAtZero: true,
                            title: {
                                display: true,
                                text: 'Items Sold'
                            },
                            grid: {
                                drawOnChartArea: false
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            position: 'top'
                        }
                    }
                }
            });

            // Payment Methods Chart (Doughnut)
            if (paymentLabels.length > 0) {
                const paymentCtx = document.getElementById('paymentChart').getContext('2d');
                new Chart(paymentCtx, {
                    type: 'doughnut',
                    data: {
                        labels: paymentLabels,
                        datasets: [{
                            data: paymentData,
                            backgroundColor: paymentColors,
                            borderWidth: 2,
                            borderColor: '#ffffff'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'right'
                            },
                            tooltip: {
                                callbacks: {
                                    label: function(context) {
                                        const label = context.label || '';
                                        const value = context.raw || 0;
                                        const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                        const percentage = Math.round((value / total) * 100);
                                        return `${label}: ₹${value.toFixed(2)} (${percentage}%)`;
                                    }
                                }
                            }
                        }
                    }
                });
            }

            // Sale Type Chart (Pie)
            if (saleTypeLabels.length > 0) {
                const saleTypeCtx = document.getElementById('saleTypeChart').getContext('2d');
                new Chart(saleTypeCtx, {
                    type: 'pie',
                    data: {
                        labels: saleTypeLabels,
                        datasets: [{
                            data: saleTypeData,
                            backgroundColor: saleTypeColors,
                            borderWidth: 2,
                            borderColor: '#ffffff'
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: false,
                        plugins: {
                            legend: {
                                position: 'right'
                            }
                        }
                    }
                });
            }

            // Hourly Sales Chart (Bar)
            const hourlyCtx = document.getElementById('hourlyChart').getContext('2d');
            new Chart(hourlyCtx, {
                type: 'bar',
                data: {
                    labels: hourlyLabels,
                    datasets: [{
                        label: 'Hourly Revenue (₹)',
                        data: hourlyData,
                        backgroundColor: 'rgba(46, 125, 50, 0.7)',
                        borderColor: '#2e7d32',
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    scales: {
                        y: {
                            beginAtZero: true,
                            title: {
                                display: true,
                                text: 'Revenue (₹)'
                            }
                        },
                        x: {
                            title: {
                                display: true,
                                text: 'Hour of Day'
                            }
                        }
                    },
                    plugins: {
                        legend: {
                            display: false
                        }
                    }
                }
            });
        });

        // Utility functions
        function resetFilters() {
            const url = new URL(window.location.href);
            url.searchParams.delete('start_date');
            url.searchParams.delete('end_date');
            url.searchParams.delete('report_type');
            window.location.href = url.toString();
        }

        // Date validation
        const startDateInput = document.querySelector('input[name="start_date"]');
        const endDateInput = document.querySelector('input[name="end_date"]');
        
        if (startDateInput && endDateInput) {
            startDateInput.addEventListener('change', function() {
                if (this.value > endDateInput.value) {
                    endDateInput.value = this.value;
                }
                endDateInput.min = this.value;
            });

            endDateInput.addEventListener('change', function() {
                if (this.value < startDateInput.value) {
                    startDateInput.value = this.value;
                }
                startDateInput.max = this.value;
            });
        }

        // Update current time
        function updateTime() {
            const now = new Date();
            const timeString = now.toLocaleTimeString([], {hour: '2-digit', minute:'2-digit'});
            const dateString = now.toLocaleDateString();
            const timeElement = document.getElementById('currentTime');
            if (timeElement) {
                timeElement.textContent = `${dateString} ${timeString}`;
            }
        }

        // Menu toggle for responsive sidebar
        const menuToggle = document.getElementById('menuToggle');
        if (menuToggle) {
            menuToggle.addEventListener('click', function() {
                document.getElementById('sidebar').classList.toggle('active');
            });
        }

        // Initialize time
        updateTime();
        setInterval(updateTime, 60000);
    </script>
</body>
</html>