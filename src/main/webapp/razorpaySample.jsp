<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>Doctor Consultation Payment</title>

    <!-- Razorpay Checkout -->
    <script src="https://checkout.razorpay.com/v1/checkout.js"></script>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<%
    // SAMPLE VALUES
    String razorpayKeyId = "rzp_live_RQyQuv9T5qsyyv"; // Use TEST key
    int amountInPaise = 1000; // ₹500
    String patientName = "John Doe";
    String patientEmail = "john@example.com";
%>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            <div class="card shadow p-4 text-center">
                <h3 class="mb-3">Confirm Payment</h3>
                <p class="text-muted">Doctor Consultation Fee</p>

                <h4 class="fw-bold">₹500</h4>

                <button id="payBtn" class="btn btn-success btn-lg mt-3 w-100">
                    Pay via UPI
                </button>

                <p class="text-muted mt-3" style="font-size:14px;">
                    Google Pay • PhonePe • Paytm • BHIM
                </p>
            </div>
        </div>
    </div>
</div>

<script>
document.getElementById('payBtn').onclick = function () {

    var options = {
        key: "<%= razorpayKeyId %>",
        amount: "<%= amountInPaise %>",
        currency: "INR",
        name: "CareSuite Healthcare",
        description: "Doctor Consultation Fee",

        method: {
            upi: true,
            card: false,
            netbanking: false,
            wallet: false
        },

        prefill: {
            name: "<%= patientName %>",
            email: "<%= patientEmail %>"
        },

        theme: {
            color: "#8CB369"
        },

        handler: function (response) {
            alert(
              "Payment Successful!\n" +
              "Payment ID: " + response.razorpay_payment_id
            );

            // Send payment_id to backend if needed
            window.location.href =
              "paymentSuccess.jsp?paymentId=" + response.razorpay_payment_id;
        }
    };

    var rzp = new Razorpay(options);
    rzp.open();
};
</script>

</body>
</html>
