<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Jitsi Video Call Demo</title>

    <!-- Load Jitsi Meet API -->
    <script src="https://meet.jit.si/external_api.js"></script>

    <style>
        body {
            margin: 0;
            padding: 0;
            background: #eceff1;
            font-family: Arial, sans-serif;
        }

        #container {
            width: 100vw;
            height: 100vh;
        }

        #header {
            background: #1a73e8;
            color: white;
            padding: 12px 18px;
            font-size: 20px;
            font-weight: bold;
        }
    </style>
</head>

<body>

<div id="header">🔵 Jitsi Video Call – Demo</div>
<div id="container"></div>

<script>
    // Create a random room ID every time
    const roomName = "DemoRoom_" + Math.floor(Math.random() * 1000000);

    const domain = "meet.jit.si";

    const options = {
        roomName: roomName,
        width: "100%",
        height: "100%",
        parentNode: document.querySelector('#container'),
        userInfo: {
            displayName: "Guest User"
        }
    };

    const api = new JitsiMeetExternalAPI(domain, options);

    api.addEventListener("videoConferenceJoined", () => {
        console.log("User joined the call. Room:", roomName);
    });

    api.addEventListener("readyToClose", () => {
        alert("Call ended!");
    });
</script>

</body>
</html>
