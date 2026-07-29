<%@ page import="java.io.*, java.net.*, org.json.*" %>
<%@ page import="java.sql.*, java.util.*, java.text.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String prompt = request.getParameter("prompt");
    String output = "";

    if (prompt != null && !prompt.isEmpty()) {
        try {
            String apiKey = "sk-proj-****************************************************************"; 
            String endpoint = "https://api.openai.com/v1/chat/completions";

            JSONArray messages = new JSONArray();
            JSONObject systemMsg = new JSONObject();
            systemMsg.put("role", "system");
            systemMsg.put("content",
                "You are a medical assistant. Provide general advice only. " +
                "Do not diagnose or prescribe medicine. Ask 2 follow-up questions. " +
                "Mention urgent symptoms requiring hospital."
            );
            messages.put(systemMsg);

            JSONObject userMsg = new JSONObject();
            userMsg.put("role", "user");
            userMsg.put("content", prompt);
            messages.put(userMsg);

            JSONObject reqBody = new JSONObject();
            reqBody.put("model", "gpt-4.1-mini");
            reqBody.put("messages", messages);

            URL url = new URL(endpoint);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("Authorization", "Bearer " + apiKey);
            conn.setDoOutput(true);

            OutputStream os = conn.getOutputStream();
            os.write(reqBody.toString().getBytes("UTF-8"));
            os.close();

            BufferedReader br = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), "UTF-8"));
            StringBuilder apiRes = new StringBuilder();
            String line;
            while ((line = br.readLine()) != null) apiRes.append(line);
            br.close();

            JSONObject jsonRes = new JSONObject(apiRes.toString());
            output = jsonRes.getJSONArray("choices")
                            .getJSONObject(0)
                            .getJSONObject("message")
                            .getString("content");
        } catch(Exception e) {
            output = "⚠️ Error connecting to AI";
        }
     // Symptom keyword based department detection
        String speciality = "General";

        String text = prompt.toLowerCase();
        if (text.contains("chest") || text.contains("heart")) speciality = "Cardiology";
        else if (text.contains("skin") || text.contains("rash") || text.contains("itch")) speciality = "Dermatology";
        else if (text.contains("headache") || text.contains("migraine") || text.contains("brain")) speciality = "Neurology";
        else if (text.contains("stomach") || text.contains("abdomen")) speciality = "Gastroenterology";

        // Fetch hospital suggestion from database
        String hospitalSuggestion = "";

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            Connection conn = DriverManager.getConnection(
                "jdbc:mysql://findmyflat-db-poc.mysql.database.azure.com:3306/mediconnect" +
                "?useSSL=true&requireSSL=true&verifyServerCertificate=false&allowPublicKeyRetrieval=true",
                "fmfadmin",
                "@Azure#2025Db!"
            );

            String sql = "SELECT id,name FROM hospitals WHERE specialization LIKE ? LIMIT 3";

            PreparedStatement ps = conn.prepareStatement(sql);
            ps.setString(1, "%" + speciality + "%");
            ResultSet rs = ps.executeQuery();

            StringBuilder sb = new StringBuilder();
            while (rs.next()) {
                int hid = rs.getInt("id");
                String hname = rs.getString("name");

                sb.append("<a href='http://localhost:8080/Healthcare/Bookappointment.jsp?hospital_id=")
                  .append(hid)
                  .append("' class='hospital-link'>")
                  .append("🏥 ")
                  .append(hname)
                  .append("</a><br>");
            }
            hospitalSuggestion = sb.toString();


            rs.close(); ps.close(); conn.close();
        } catch(Exception e) {
            hospitalSuggestion = "⚠ No hospital info available right now";
        }

        // Append hospital section to AI output
        output += "\n\n🔍 Suggested Department: <b>" + speciality + "</b><br><br>";
output += (hospitalSuggestion.isEmpty() 
    ? "No related hospitals found." 
    : "<u>Recommended Hospitals:</u><br><br>" + hospitalSuggestion);



        out.print(output);
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Voice Medical Assistant</title>
</head>
<body>
<style>
body {
    font-family: Arial;
    background: #eef2f3;
    text-align: center;
    padding-top: 100px;
}

.mic-btn {
    width: 120px;
    height: 120px;
    border-radius: 50%;
    background: #0078ff;
    color: #fff;
    font-size: 50px;
    border: none;
    cursor: pointer;
    outline: none;
    transition: .3s;
}

.mic-btn.listening {
    background: #ef4444;
    animation: pulse 1.4s infinite;
}

@keyframes pulse {
    0% { transform: scale(1); box-shadow: 0 0 0 0 rgba(239,68,68,0.7); }
    70% { transform: scale(1.15); box-shadow: 0 0 15px 20px rgba(239,68,68,0); }
    100% { transform: scale(1); }
}

.wave {
    display: none;
    width: 200px;
    height: 8px;
    background: linear-gradient(90deg, #0078ff, #00d4ff);
    margin: 30px auto;
    animation: wave 0.5s infinite alternate ease-in-out;
    border-radius: 10px;
}

@keyframes wave {
    0% { transform: scaleX(0.4); }
    100% { transform: scaleX(1.6); }
}

.status {
    margin-top: 25px;
    font-size: 18px;
    color: #444;
}
.hospital-link {
    display: inline-block;
    background: #0078ff;
    color: #fff;
    padding: 8px 12px;
    margin-top: 8px;
    border-radius: 6px;
    text-decoration: none;
    transition: 0.3s;
}

.hospital-link:hover {
    background: #0056b3;
}

</style>

<button id="micBtn" class="mic-btn" onclick="startVoice()">🎙</button>

<div id="wave" class="wave"></div>
<p id="status" class="status">Tap mic & speak</p>
<div id="responseBox" 
     style="margin-top:20px; font-size:18px; padding:15px; width:70%; margin:auto;
            background:#fff; border-radius:10px; box-shadow:0 2px 10px rgba(0,0,0,0.1);
            text-align:left; white-space:pre-line; display:none;">
</div>


<script>
const recognition = new (window.SpeechRecognition || window.webkitSpeechRecognition)();
recognition.lang = "en-US";

const mic = document.getElementById("micBtn");
const wave = document.getElementById("wave");
const status = document.getElementById("status");

function startVoice(){
    navigator.mediaDevices.getUserMedia({audio:true}).then(()=>{
        mic.classList.add("listening");
        wave.style.display = "block";
        status.innerText = "Listening...";
        recognition.start();
    });
}

recognition.onresult = async function(event){
    mic.classList.remove("listening");
    wave.style.display = "none";
    status.innerText = "Processing...";

    let voiceText = event.results[0][0].transcript;

    let response = await fetch("new.jsp?ajax=1&prompt=" + encodeURIComponent(voiceText));
    let reply = await response.text();
    
    let box = document.getElementById("responseBox");
    box.style.display = "block";
    box.innerHTML = reply;



    status.innerText = "Speaking response...";
    let tts = new SpeechSynthesisUtterance(reply);
    speechSynthesis.speak(tts);

    tts.onend = ()=> status.innerText = "Tap mic to speak again";
};

recognition.onerror = ()=> {
    mic.classList.remove("listening");
    wave.style.display = "none";
    status.innerText = "Voice error — try again";
};
</script>
</body>

</html>
