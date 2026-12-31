<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<!DOCTYPE html>
<html>
<head>
    <title>MessSystem - Book Slot</title>
    <style>
        body { font-family: Arial, sans-serif; background: #fff8e7; text-align: center; }
        h1 { color: #d62828; }
        .slot { display: inline-block; margin: 10px; padding: 18px 28px;
                background: white; border: 2px solid #f9a602; border-radius: 12px;
                text-decoration: none; color: #333; font-weight: bold; }
        .slot:hover { background: #f9a602; }
        .full { opacity: 0.4; pointer-events: none; }
    </style>
</head>
<body>
    <h1>Choose your time slot</h1>
    <h3><%= request.getAttribute("itemName") %> - Rs.<%= request.getAttribute("itemPrice") %></h3>

    <%
        List<Map<String,Object>> slots = (List<Map<String,Object>>) request.getAttribute("slots");
        for (Map<String,Object> s : slots) {
            int left = (Integer) s.get("left");
    %>
        <a class="slot <%= left <= 0 ? "full" : "" %>"
           href="PlaceOrderServlet?item_id=<%= request.getAttribute("itemId") %>&slot_id=<%= s.get("slotId") %>">
            <%= s.get("start") %> - <%= s.get("end") %><br>
            <small><%= left > 0 ? left + " seats left" : "FULL" %></small>
        </a>
    <% } %>

    <p><a href="home.jsp">&larr; Back to menu</a></p>
</body>
</html>