<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<%@ page import="java.math.BigDecimal" %>

<%
Integer pharmacistId = (Integer) session.getAttribute("pharmacist_id");
Integer pharmacy_id = (Integer) session.getAttribute("pharmacy_id");
String role = (String) session.getAttribute("role");
String name = (String) session.getAttribute("name");
String pharmacyName = (String) session.getAttribute("pharmacy_name");
Integer hospital_id = (Integer) session.getAttribute("hospital_id");
    
    if (pharmacistId == null || role == null || !"pharmacist".equals(role)) {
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
    "  COUNT(DISTINCT pb.pharmacy_id) AS active_pharmacies, " +
    "  COUNT(pbi.id) AS total_items_sold, " +
    "  COUNT(DISTINCT pbi.batch_no) AS unique_medicines_sold, " +
    "  MAX(pb.total_amount) AS highest_bill_amount, " +
    "  MIN(pb.total_amount) AS lowest_bill_amount, " +
    "  COUNT(DISTINCT pd.pharmacist_id) AS pharmacists_involved " +
    "FROM pharmacy_bills pb " +
    "LEFT JOIN pharmacy_bill_items pbi " +
    "       ON pb.bill_id = pbi.bill_id " +
    "LEFT JOIN pharmacy_dispense pd " +
    "       ON pb.prescription_id = pd.prescription_id " +
    "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
    "  AND pb.pharmacy_id = ?";

        
        pstmt = conn.prepareStatement(summaryQuery);
        pstmt.setString(1, startDate);
        pstmt.setString(2, endDate);
        pstmt.setInt(3, pharmacy_id);
        rs = pstmt.executeQuery();
        
        if (rs.next()) {
            summaryStats.put("total_transactions", rs.getInt("total_transactions"));
            summaryStats.put("total_revenue", rs.getObject("total_revenue") != null ? 
                            rs.getBigDecimal("total_revenue").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
            summaryStats.put("avg_transaction_value", rs.getObject("avg_transaction_value") != null ? 
                            rs.getBigDecimal("avg_transaction_value").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
            summaryStats.put("active_pharmacies", rs.getInt("active_pharmacies"));
            summaryStats.put("total_items_sold", rs.getInt("total_items_sold"));
            summaryStats.put("unique_medicines_sold", rs.getInt("unique_medicines_sold"));
            summaryStats.put("highest_bill_amount", rs.getObject("highest_bill_amount") != null ? 
                            rs.getBigDecimal("highest_bill_amount").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
            summaryStats.put("lowest_bill_amount", rs.getObject("lowest_bill_amount") != null ? 
                            rs.getBigDecimal("lowest_bill_amount").setScale(2, BigDecimal.ROUND_HALF_UP) : BigDecimal.ZERO);
            summaryStats.put("pharmacists_involved", rs.getInt("pharmacists_involved"));
        }
        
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
        pstmt.setInt(3, pharmacy_id);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> payment = new HashMap<>();
            payment.put("mode", rs.getString("payment_mode"));
            payment.put("count", rs.getInt("bills_count"));
            payment.put("amount", rs.getBigDecimal("total_amount").setScale(2, BigDecimal.ROUND_HALF_UP));
            paymentMethods.add(payment);
        }
        
        // 3. TOP SELLING MEDICINES
        String topMedQuery = 
            "SELECT " +
            "  pbi.batch_no, " +
            "  SUM(pbi.quantity) as total_quantity, " +
            "  SUM(pbi.quantity * pbi.price) as revenue, " +
            "  COUNT(DISTINCT pb.bill_id) as bills_appeared_in " +
            "FROM pharmacy_bill_items pbi " +
            "JOIN pharmacy_bills pb ON pbi.bill_id = pb.bill_id " +
            "WHERE pb.bill_date BETWEEN ? AND ? + INTERVAL 1 DAY " +
            "  AND pb.pharmacy_id = ? " +
            "GROUP BY pbi.batch_no " +
            "ORDER BY revenue DESC " +
            "LIMIT 10";
        
        pstmt = conn.prepareStatement(topMedQuery);
        pstmt.setString(1, startDate);
        pstmt.setString(2, endDate);
        pstmt.setInt(3, pharmacy_id);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> medicine = new HashMap<>();
            medicine.put("batch_no", rs.getString("batch_no"));
            medicine.put("quantity", rs.getInt("total_quantity"));
            medicine.put("revenue", rs.getBigDecimal("revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
            medicine.put("bills", rs.getInt("bills_appeared_in"));
            
            // Categorize medicine based on batch number
            String batch = rs.getString("batch_no");
            String category = "Other";
            if (batch != null) {
                if (batch.contains("PARA")) category = "Pain Relief";
                else if (batch.contains("AMOX")) category = "Antibiotics";
                else if (batch.contains("INSULIN")) category = "Chronic Care";
                else if (batch.contains("INIT")) category = "Initial Supplies";
                else if (batch.contains("BATCH-2025")) category = "General Medicine";
            }
            medicine.put("category", category);
            
            topMedicines.add(medicine);
        }
        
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

        pstmt.setString(1, startDate);   // yyyy-MM-dd
        pstmt.setString(2, endDate);     // yyyy-MM-dd
        pstmt.setInt(3, pharmacy_id);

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
        
        // 5. PRESCRIPTION VS WALK-IN SALES
        String saleTypeQuery =
    "SELECT " +
    "  CASE " +
    "    WHEN pb.prescription_id IS NULL THEN 'Walk-in Sale' " +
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
        pstmt.setInt(3, pharmacy_id);
        rs = pstmt.executeQuery();
        
        while (rs.next()) {
            Map<String, Object> saleType = new HashMap<>();
            saleType.put("type", rs.getString("sale_type"));
            saleType.put("count", rs.getInt("bills_count"));
            saleType.put("revenue", rs.getBigDecimal("total_revenue").setScale(2, BigDecimal.ROUND_HALF_UP));
            saleType.put("avg_value", rs.getBigDecimal("avg_bill_value").setScale(2, BigDecimal.ROUND_HALF_UP));
            prescriptionVsWalkin.add(saleType);
        }
        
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
        pstmt.setInt(3, pharmacy_id);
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
    <title>Pharmacy Reports | CareSuite Pharmacy</title>
    
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <!-- Font Awesome -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <style>
        :root {
            --primary-color: #2e7d32; /* Deep green */
            --primary-light: #e8f5e9;
            --primary-dark: #1b5e20;
            --secondary-color: #4caf50; /* Light green */
            --accent: #8bc34a; /* Lime green */
            --success: #4caf50; /* Green */
            --warning: #ff9800; /* Orange */
            --danger: #f44336; /* Red */
            --light: #f8f9fa;
            --dark-gray: #212529;
            --medium-gray:#4b8a4f;
            --text-dark: #34af3d;
            --text-muted: #6c757d;
            --border: #dee2e6;
            --shadow: 0 4px 6px rgba(46, 125, 50, 0.07);
            --shadow-lg: 0 10px 15px rgba(46, 125, 50, 0.1);
            --radius: 8px;
            --transition: all 0.3s ease;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #f0f9ff 0%, #f8fafc 100%);
            color: var(--text-dark);
            line-height: 1.6;
            min-height: 100vh;
        }

        /* Dashboard Layout */
        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar - Blue Theme */
        .sidebar {
            width: 280px;
            background: linear-gradient(180deg, var(--primary-dark) 0%, var(--primary-color) 100%);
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

        .pharmacist-profile {
            padding: 2rem;
            text-align: center;
            border-bottom: 1px solid rgba(255, 255, 255, 0.15);
        }

        .pharmacist-avatar {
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
            margin-left: 280px;
            padding: 2rem;
            min-height: 100vh;
        }

        /* Top Header */
        .top-header {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem 2rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow-lg);
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
            border-left: 6px solid var(--primary-color);
        }

        .welcome-section h1 {
            font-size: 1.875rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .welcome-section p {
            color: var(--dark-gray);
            margin-bottom: 0;
            font-size: 1.1rem;
        }

        .header-actions {
            display: flex;
            gap: 1rem;
            align-items: center;
        }

        /* Filters */
        .filters-container {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            margin-bottom: 2rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--medium-gray);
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
            color: var(--text-dark);
        }

        .search-box input,
        .filter-group select,
        .filter-group input {
            width: 100%;
            padding: 0.75rem 1rem;
            border: 2px solid var(--medium-gray);
            border-radius: 10px;
            font-size: 0.95rem;
            transition: var(--transition);
            background: white;
        }

        .search-box input:focus,
        .filter-group select:focus,
        .filter-group input:focus {
            outline: none;
            border-color: var(--primary-color);
            box-shadow: 0 0 0 3px rgba(59, 130, 246, 0.15);
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .stat-card {
            background: white;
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

        .stat-card.revenue { border-top-color: var(--primary-color); }
        .stat-card.transactions { border-top-color: var(--secondary-color); }
        .stat-card.items { border-top-color: #2196f3; }
        .stat-card.avg { border-top-color: #ff9800; }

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

        .stat-card.revenue .stat-icon { background: var(--primary-light); color: var(--primary-color); }
        .stat-card.transactions .stat-icon { background: #D1FAE5; color: var(--secondary-color); }
        .stat-card.items .stat-icon { background: #E3F2FD; color: #2196f3; }
        .stat-card.avg .stat-icon { background: #FFF3E0; color: #ff9800; }

        .stat-number {
            font-size: 2rem;
            font-weight: 800;
            color: var(--text-dark);
            margin-bottom: 0.25rem;
        }

        .stat-label {
            font-size: 0.875rem;
            color: var(--dark-gray);
            font-weight: 600;
        }

        /* Charts Container */
        .charts-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(400px, 1fr));
            gap: 1.5rem;
            margin-bottom: 2rem;
        }

        .chart-card {
            background: white;
            border-radius: var(--radius);
            padding: 1.5rem;
            box-shadow: var(--shadow);
            border: 1px solid var(--medium-gray);
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 1.5rem;
        }

        .chart-title {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
        }

        .chart-container {
            position: relative;
            height: 300px;
        }

        /* Tables */
        .table-container {
            background: white;
            border-radius: var(--radius);
            box-shadow: var(--shadow-lg);
            overflow: hidden;
            border: 1px solid var(--medium-gray);
            margin-bottom: 2rem;
        }

        .table-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--medium-gray);
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: var(--light);
        }

        .table-header h3 {
            font-size: 1.25rem;
            font-weight: 700;
            color: var(--primary-dark);
            margin: 0;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .table {
            width: 100%;
            border-collapse: collapse;
            margin: 0;
        }

        .table thead {
            background: linear-gradient(135deg, var(--primary-light), #E0F2FE);
        }

        .table th {
            padding: 1rem 1.25rem;
            text-align: left;
            font-weight: 600;
            color: var(--primary-dark);
            font-size: 0.875rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 2px solid var(--primary-color);
        }

        .table td {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--medium-gray);
            vertical-align: middle;
        }

        .table tbody tr {
            transition: var(--transition);
        }

        .table tbody tr:hover {
            background: var(--light);
        }

        /* Badges */
        .badge {
            padding: 0.5rem 1rem;
            border-radius: 20px;
            font-weight: 600;
            font-size: 0.875rem;
        }

        .badge-success {
            background: #E8F5E9;
            color: var(--success);
        }

        .badge-primary {
            background: var(--primary-light);
            color: var(--primary-color);
        }

        .badge-warning {
            background: #FFF3E0;
            color: var(--warning);
        }

        /* Button Styles */
        .btn {
            padding: 0.75rem 1.5rem;
            border-radius: 12px;
            font-weight: 600;
            border: none;
            transition: var(--transition);
            display: inline-flex;
            align-items: center;
            gap: 10px;
            font-size: 0.95rem;
            cursor: pointer;
            text-decoration: none;
        }

        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 15px rgba(0, 0, 0, 0.1);
        }

        .btn-primary {
            background: linear-gradient(135deg, var(--primary-color), var(--primary-dark));
            color: white;
            border: none;
        }

        .btn-primary:hover {
            background: linear-gradient(135deg, var(--primary-dark), #1E40AF);
            color: white;
        }

        .btn-secondary {
            background: white;
            color: var(--dark-gray);
            border: 2px solid var(--medium-gray);
        }

        .btn-secondary:hover {
            background: var(--light);
            color: var(--text-dark);
            border-color: var(--medium-gray);
        }

        .btn-success {
            background: linear-gradient(135deg, var(--success), #0c7c24);
            color: white;
        }

        /* Responsive Design */
        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
                padding: 1rem 0;
            }
            
            .sidebar .brand-text,
            .sidebar .nav-text,
            .sidebar .pharmacist-profile {
                display: none;
            }
            
            .sidebar .brand-icon {
                width: 40px;
                height: 40px;
            }
            
            .main-content {
                margin-left: 80px;
                padding: 1rem;
            }
            
            .top-header {
                padding: 1.25rem 1.5rem;
            }
            
            .filters-grid {
                grid-template-columns: 1fr;
            }
            
            .stats-grid {
                grid-template-columns: 1fr;
            }
            
            .charts-grid {
                grid-template-columns: 1fr;
            }
            
            .table-header {
                flex-direction: column;
                gap: 1rem;
                text-align: center;
            }
            
            .chart-container {
                height: 250px;
            }
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 3rem 2rem;
            color: var(--dark-gray);
        }

        .empty-state i {
            font-size: 3rem;
            margin-bottom: 1rem;
            color: var(--primary-light);
        }

        .empty-state h4 {
            font-size: 1.25rem;
            color: var(--text-dark);
            margin-bottom: 0.5rem;
        }

        /* Report Period Display */
        .period-display {
            background: var(--primary-light);
            padding: 1rem;
            border-radius: var(--radius);
            margin-bottom: 1.5rem;
            text-align: center;
            border-left: 4px solid var(--primary-color);
        }

        .period-display h5 {
            color: var(--primary-dark);
            margin-bottom: 0.5rem;
        }

        .period-display .badge {
            font-size: 1rem;
            padding: 0.5rem 1.5rem;
        }
    </style>
</head>
<body>
    <div class="dashboard-container">
        <!-- Sidebar -->
        <div class="sidebar">
            <div class="sidebar-header">
                <div class="brand">
                    <div class="brand">
                        <img src="uploads/logo.png" alt="CareSuite Logo" style="width: 40px; height: 40px; object-fit: contain;border-radius: 50%;">
                    </div>
                    <span class="brand-text">CareSuite</span>
                </div>
            </div>
            
            <div class="pharmacist-profile">
                <div class="pharmacist-avatar">
                    <i class="fas fa-user-md"></i>
                </div>
                <h6 class="mb-2 fw-bold"><%= name %></h6>
                <p class="small mb-0 opacity-90"><i class="fas fa-user-tag me-1"></i> Pharmacist</p>
                <p class="small mt-2 mb-0 opacity-75">
                    <i class="fas fa-pharmacy me-1"></i> <%= pharmacyName != null ? pharmacyName : "Pharmacy" %>
                </p>
            </div>
            
            <ul class="nav-menu">
                <li class="nav-item">
                    <a href="pharmacy_dashboard.jsp" class="nav-link">
                        <i class="fas fa-tachometer-alt nav-icon"></i>
                        <span class="nav-text">Dashboard</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="add_medicine.jsp" class="nav-link">
                        <i class="fas fa-capsules nav-icon"></i>
                        <span class="nav-text">Medicines</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacy_stocks.jsp" class="nav-link">
                        <i class="fas fa-boxes nav-icon"></i>
                        <span class="nav-text">Stock Management</span>
                    </a>
                </li>
                
                <li class="nav-item">
                    <a href="pharmacy-reports.jsp" class="nav-link active">
                        <i class="fas fa-chart-bar nav-icon"></i>
                        <span class="nav-text">Reports</span>
                    </a>
                </li>
                <li class="nav-item">
                    <a href="pharmacist_profile.jsp" class="nav-link">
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
                <div class="welcome-section">
                    <h1><i class="fas fa-chart-bar me-2 text-primary"></i>Pharmacy Reports</h1>
                    <p><i class="fas fa-analytics me-1"></i> Sales analytics and performance metrics</p>
                </div>
                <div class="header-actions">
                    <button class="btn btn-secondary" onclick="printReport()">
                        <i class="fas fa-print"></i> Print Report
                    </button>
                    <button class="btn btn-success" onclick="exportReport()">
                        <i class="fas fa-file-export"></i> Export
                    </button>
                </div>
            </div>

            <!-- Report Period -->
            <div class="period-display">
                <h5><i class="far fa-calendar-alt me-2"></i>Report Period</h5>
                <span class="badge badge-primary">
                    <%= startDate %> to <%= endDate %>
                </span>
            </div>

            <!-- Filters -->
            <div class="filters-container">
                <form method="GET" action="pharmacy-reports.jsp" class="filters-grid">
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
                        <div style="display: flex; gap: 0.5rem;">
                            <button type="submit" class="btn btn-primary">
                                <i class="fas fa-filter"></i> Apply Filters
                            </button>
                            <button type="button" class="btn btn-secondary" onclick="resetFilters()">
                                <i class="fas fa-redo"></i> Reset
                            </button>
                        </div>
                    </div>
                </form>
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
                    <table class="table">
                        <thead>
                            <tr>
                                <th>#</th>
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
                                <td colspan="6" class="text-center py-4">
                                    <div class="empty-state">
                                        <i class="fas fa-chart-bar"></i>
                                        <h5>No sales data available</h5>
                                        <p>No medicine sales in the selected period</p>
                                    </div>
                                </td>
                            </tr>
                            <% } else { 
                                int rank = 1;
                                for (Map<String, Object> med : topMedicines) { 
                            %>
                            <tr>
                                <td><span class="badge <%= rank <= 3 ? "badge-warning" : "badge-primary" %>"><%= rank %></span></td>
                                <td><strong><%= med.get("batch_no") %></strong></td>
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
                    <table class="table">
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
                                <td colspan="5" class="text-center py-4">
                                    <div class="empty-state">
                                        <i class="fas fa-calendar-times"></i>
                                        <h5>No sales data available</h5>
                                        <p>No transactions in the selected period</p>
                                    </div>
                                </td>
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

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
    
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
        const paymentColors = ['#2e7d32', '#4caf50', '#8bc34a', '#cddc39', '#ffeb3b'];

        <% for (Map<String, Object> payment : paymentMethods) { %>
            paymentLabels.push('<%= payment.get("mode") %>');
            paymentData.push(<%= ((BigDecimal) payment.get("amount")).doubleValue() %>);
        <% } %>

        const saleTypeLabels = [];
        const saleTypeData = [];
        const saleTypeColors = ['#2196f3', '#ff9800'];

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
            hourlyData.push(0); // Default to 0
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
                        borderColor: '#2196f3',
                        backgroundColor: 'rgba(33, 150, 243, 0.1)',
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

            // Sale Type Chart (Pie)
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

        function printReport() {
            window.print();
        }

        function exportReport() {
            // Create export data
            const exportData = {
    period: {
        start: "<%= startDate %>",
        end: "<%= endDate %>"
    }
};

            
            // Convert to JSON and download
            const dataStr = JSON.stringify(exportData, null, 2);
            const dataUri = 'data:application/json;charset=utf-8,'+ encodeURIComponent(dataStr);
            
            const exportFileDefaultName = 'pharmacy-report-<%= startDate %>-to-<%= endDate %>.json';
            
            const linkElement = document.createElement('a');
            linkElement.setAttribute('href', dataUri);
            linkElement.setAttribute('download', exportFileDefaultName);
            linkElement.click();
            
            alert('Report exported successfully!');
        }

        // Date validation
        document.querySelector('input[name="start_date"]').addEventListener('change', function() {
            const endDateInput = document.querySelector('input[name="end_date"]');
            if (this.value > endDateInput.value) {
                endDateInput.value = this.value;
            }
            endDateInput.min = this.value;
        });

        document.querySelector('input[name="end_date"]').addEventListener('change', function() {
            const startDateInput = document.querySelector('input[name="start_date"]');
            if (this.value < startDateInput.value) {
                startDateInput.value = this.value;
            }
            startDateInput.max = this.value;
        });
    </script>
</body>
</html>