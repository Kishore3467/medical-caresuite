package chat;

import javax.websocket.OnClose;
import javax.websocket.OnError;
import javax.websocket.OnMessage;
import javax.websocket.OnOpen;
import javax.websocket.Session;
import javax.websocket.server.ServerEndpoint;

import com.hospital.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import org.json.JSONObject;



import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

@ServerEndpoint("/groupchat")
public class GroupChatEndpoint {

    private static final Set<Session> clients =
            Collections.synchronizedSet(new HashSet<>());

    @OnOpen
    public void onOpen(Session session) {

        String query = session.getQueryString();

        if (query == null || !query.startsWith("hospitalId=")) {
            System.out.println("❌ WS rejected: hospitalId missing");
            try {
                session.close();
            } catch (Exception ignored) {}
            return;
        }

        int hospitalId;
        try {
            hospitalId = Integer.parseInt(query.split("=")[1]);
        } catch (Exception e) {
            System.out.println("❌ WS rejected: invalid hospitalId");
            try {
                session.close();
            } catch (Exception ignored) {}
            return;
        }

        session.getUserProperties().put("hospitalId", hospitalId);
        clients.add(session);

        System.out.println("✔ WS Connected | hospitalId=" + hospitalId);
    }



     @OnMessage
    public void onMessage(String jsonMessage, Session sender) {

        Integer senderHospitalId =
            (Integer) sender.getUserProperties().get("hospitalId");

        if (senderHospitalId == null) return;

        JSONObject obj = new JSONObject(jsonMessage);

        // 🔒 FORCE hospitalId from session (security fix)
        obj.put("hospitalId", senderHospitalId);

        saveChatMessage(obj);

        synchronized (clients) {
            for (Session client : clients) {
                if (!client.isOpen()) continue;

                Integer clientHospitalId =
                    (Integer) client.getUserProperties().get("hospitalId");

                if (senderHospitalId.equals(clientHospitalId)) {
                    client.getAsyncRemote().sendText(obj.toString());
                }
            }
        }
    }



    
     private void saveChatMessage(JSONObject obj) {

    	    Connection con = null;
    	    PreparedStatement ps = null;

    	    try {
    	        int hospitalId = obj.getInt("hospitalId");
    	        int senderUserId = obj.getInt("senderUserId");
    	        String senderRole = obj.getString("senderRole");
    	        String senderName = obj.getString("senderName");
    	        String message = obj.getString("text");

    	        con = DBConnection.getConnection();
    	        ps = con.prepareStatement(
    	            "INSERT INTO hospital_chat " +
    	            "(hospital_id, sender_user_id, sender_role, sender_name, message) " +
    	            "VALUES (?, ?, ?, ?, ?)"
    	        );

    	        ps.setInt(1, hospitalId);
    	        ps.setInt(2, senderUserId);
    	        ps.setString(3, senderRole);
    	        ps.setString(4, senderName);
    	        ps.setString(5, message);

    	        ps.executeUpdate();

    	    } catch (Exception e) {
    	        e.printStackTrace();
    	    } finally {
    	        try { if (ps != null) ps.close(); } catch (Exception ignored) {}
    	        try { if (con != null) con.close(); } catch (Exception ignored) {}
    	    }
    	}




    @OnClose
    public void onClose(Session session) {
        clients.remove(session);
    }

    @OnError
    public void onError(Session session, Throwable t) {
        clients.remove(session);
        t.printStackTrace();
    }

}
