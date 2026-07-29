<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>QR Test</title>
</head>
<body>

<h2>QR Code Test</h2>

<div id="qrBox"></div>

<!-- LOAD LOCAL QR LIBRARY -->
<script src="https://cdn.jsdelivr.net/npm/qrcode/build/qrcode.min.js"></script>

<script>
    console.log('QRCode loaded:', typeof QRCode);

    if (typeof QRCode === 'undefined') {
        alert('QR library NOT loaded');
    } else {
        const upiUrl = "upi://pay?pa=test@upi&pn=Test Pharmacy&am=10&cu=INR";

        QRCode.toCanvas(document.createElement('canvas'), upiUrl, {
            width: 200
        }, function (err, canvas) {
            if (err) {
                console.error(err);
            } else {
                document.getElementById('qrBox').appendChild(canvas);
            }
        });
    }
</script>

</body>
</html>
