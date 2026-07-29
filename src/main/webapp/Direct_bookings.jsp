<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.sql.*, java.util.*" %>

<%
/* =========================
   SESSION VALIDATION
========================= */
HttpSession sessionObj = request.getSession(false);
if (sessionObj == null || sessionObj.getAttribute("user_id") == null ||
    !"receptionist".equals(sessionObj.getAttribute("role"))) {
    response.sendRedirect("login.jsp");
    return;
}

int receptionistUserId = (int) sessionObj.getAttribute("user_id");

/* =========================
   DATA HOLDERS
========================= */
int hospitalId = 0;
String hospitalName = "";
List<Map<String, String>> doctors = new ArrayList<>();

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
        "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
        "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
        "fmfadmin",
        "@Azure#2025Db!"
    );

    /* =========================
       1️⃣ Get Hospital of Receptionist
    ========================= */
    ps = con.prepareStatement(
        "SELECT h.id, h.name " +
        "FROM receptionists r " +
        "JOIN hospitals h ON h.id = r.hospital_id " +
        "WHERE r.user_id = ? "
    );
    ps.setInt(1, receptionistUserId);
    rs = ps.executeQuery();

    if (rs.next()) {
        hospitalId = rs.getInt("id");
        System.out.println(hospitalId);
        hospitalName = rs.getString("name");
        System.out.println(hospitalName);
    } else {
        throw new Exception("Hospital not linked to receptionist.");
    }

    rs.close();
    ps.close();

    /* =========================
       2️⃣ Load Doctors of This Hospital
    ========================= */
    ps = con.prepareStatement(
        "SELECT id, name, specialization " +
        "FROM doctors " +
        "WHERE hospital_id = ? " +
        "ORDER BY name"
    );
    ps.setInt(1, hospitalId);
    rs = ps.executeQuery();

    while (rs.next()) {
        Map<String, String> d = new HashMap<>();
        d.put("id", rs.getString("id"));
        d.put("name", rs.getString("name"));
        d.put("specialization", rs.getString("specialization"));
        doctors.add(d);
    }

} catch (Exception e) {
    e.printStackTrace();
} finally {
    if (rs != null) try { rs.close(); } catch (Exception e) {}
    if (ps != null) try { ps.close(); } catch (Exception e) {}
    if (con != null) try { con.close(); } catch (Exception e) {}
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Walk-in Appointment | Receptionist</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

    <style>
        body {
            background: #f4f7fb;
        }
        .card {
            border-radius: 14px;
        }
        .header-card {
            background: linear-gradient(135deg, #2E7D32, #66BB6A);
            color: white;
        }
        .section-title {
            font-weight: 600;
            color: #2E7D32;
            margin-bottom: 10px;
        }
    </style>
</head>

<body>

<div class="container mt-4">

    <!-- HEADER -->
    <div class="card header-card mb-4">
        <div class="card-body d-flex justify-content-between align-items-center">
            <div>
                <h4 class="mb-1">Walk-in Appointment Booking</h4>
                <small>
                    <i class="fas fa-hospital me-2"></i>
                    <%= hospitalName %>
                </small>
            </div>
            <span class="badge bg-light text-dark">Receptionist</span>
        </div>
    </div>

    <!-- FORM CARD -->
    <div class="card shadow-sm">
        <div class="card-header bg-white fw-bold">
            <i class="fas fa-user-plus me-2"></i>Register Walk-in Patient
        </div>

        <div class="card-body">
            <form method="post" action="WalkinBookingServlet">

                <!-- PATIENT DETAILS -->
                <div class="section-title">Patient Details</div>
                <div class="row g-3 mb-4">
                    <div class="col-md-4">
                        <label class="form-label">Patient Name *</label>
                        <input type="text" name="patient_name" class="form-control" required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Mobile Number</label>
                        <input type="text" name="mobile" class="form-control">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Age</label>
                        <input type="number" name="age" class="form-control" min="0">
                    </div>
                </div>

                <!-- APPOINTMENT DETAILS -->
                <div class="section-title">Appointment Details</div>
                <div class="row g-3 mb-4">

                    <div class="col-md-4">
                        <label class="form-label">Doctor *</label>
                        <select name="doctor_id" class="form-select" required>
                            <option value="">Select Doctor</option>
                            <% for (Map<String, String> d : doctors) { %>
                                <option value="<%= d.get("id") %>">
                                    Dr. <%= d.get("name") %> — <%= d.get("specialization") %>
                                </option>
                            <% } %>
                        </select>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Appointment Date *</label>
                        <input type="date"
                               name="appointment_date"
                               class="form-control"
                               min="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>"
                               required>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label">Time Slot *</label>
                        <div class="col-md-4">
    <label class="form-label">Assigned Time Slot</label>
    <input type="text" id="displayTime" class="form-control" readonly>
    <input type="hidden" name="appointment_time" id="appointment_time">
</div>

                    </div>

                </div>

                <div class="mb-3">
                    <label class="form-label">Reason for Visit</label>
                    <input type="text" name="reason" class="form-control">
                </div>

                <!-- HIDDEN META -->
                <input type="hidden" name="hospital_id" value="<%= hospitalId %>">
                <input type="hidden" name="booking_source" value="offline">

                <!-- ACTION -->
                <div class="text-end">
                    <button type="submit" class="btn btn-success px-4">
                        <i class="fas fa-calendar-check me-2"></i>
                        Book Appointment
                    </button>
                </div>

            </form>
        </div>
    </div>

</div>

<script>
function fetchNextSlot() {
    const doctorId = document.querySelector('[name="doctor_id"]').value;
    const date = document.querySelector('[name="appointment_date"]').value;

    if (!doctorId || !date) return;

    fetch(`GetNextSlotServlet?doctor_id=${doctorId}&date=${date}`)
        .then(res => res.json())
        .then(data => {
            if (data.status === "ok") {
                document.getElementById("displayTime").value = data.display;
                document.getElementById("appointment_time").value = data.db;

                alert("Next available slot: " + data.display);
            } else {
                alert(data.message);
            }
        });
}

document.querySelector('[name="doctor_id"]').addEventListener("change", fetchNextSlot);
document.querySelector('[name="appointment_date"]').addEventListener("change", fetchNextSlot);
</script>


</body>
</html>
