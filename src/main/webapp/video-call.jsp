<%@ page language="java" contentType="text/html; charset=UTF-8" %>

<%
String roomId = request.getParameter("room");

if(roomId == null || roomId.trim().equals("")) {
    out.println("<h2>Invalid Meeting Room</h2>");
    return;
}
%>

<!DOCTYPE html>
<html>
<head>
    <title>Video Consultation</title>
    <script src='https://meet.jit.si/external_api.js'></script>
    <style>
        body {
            margin: 0;
            background: #f5f5f5;
            font-family: Arial;
        }
        #meet {
            width: 100%;
            height: 100vh;
        }
        .header {
            padding: 12px;
            background: #1a76d2;
            color: #fff;
            font-size: 20px;
            font-weight: bold;
            text-align: center;
        }
    </style>
</head>
<body>

<div class="header">MediConnect – Video Consultation</div>
<div id="meet"></div>

<script>
    const domain = "meet.jit.si";

    const options = {
        roomName: "<%= roomId %>",
        width: "100%",
        height: "100%",
        parentNode: document.querySelector('#meet'),
        userInfo: {
            displayName: "MediConnect User"
        }
    };

    const api = new JitsiMeetExternalAPI(domain, options);

    api.addListener('videoConferenceJoined', () => {
        console.log("Joined meeting:", "<%= roomId %>");
    });

    api.addListener('readyToClose', () => {
        window.location.href = "PatientDashboard.jsp";
    });

</script>

</body>
</html>
