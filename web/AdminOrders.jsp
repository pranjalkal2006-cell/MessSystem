
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Admin - MessSystem Orders</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #fff8e8;
            padding: 25px;
            color: #432300;
        }

        h1 {
            color: #df2828;
            text-align: center;
        }

        .order {
            background: white;
            padding: 20px;
            border-radius: 12px;
            margin: 18px auto;
            max-width: 750px;
            box-shadow: 0 4px 15px #ddd;
        }

        select, button {
            padding: 10px;
            border-radius: 7px;
        }

        button {
            background: #df2828;
            color: white;
            border: none;
            cursor: pointer;
        }
    </style>
</head>

<body>

<h1>MessSystem - Admin Dashboard</h1>

<% if ("1".equals(request.getParameter("updated"))) { %>
    <p style="color:green;text-align:center;">
        Order status updated!
    </p>
<% } %>

<%
    try (Connection con = DBConnection.getConnection()) {

        String sql =
            "SELECT b.*, m.name, s.start_time, s.end_time " +
            "FROM mess_bookings b " +
            "JOIN menu_items m ON b.item_id=m.item_id " +
            "JOIN mess_slots s ON b.slot_id=s.slot_id " +
            "ORDER BY b.booking_date DESC";

        try (PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                int id = rs.getInt("booking_id");
                String status = rs.getString("booking_status");
%>

<div class="order">

    <h3>Booking #MS<%= id %></h3>

    <p><strong>Student:</strong>
        <%= rs.getString("student_name") %></p>

    <p><strong>Mobile:</strong>
        <%= rs.getString("mobile") %></p>

    <p><strong>Dish:</strong>
        <%= rs.getString("name") %></p>

    <p><strong>Pickup:</strong>
        <%= rs.getTime("start_time") %> -
        <%= rs.getTime("end_time") %></p>

    <p><strong>Amount:</strong>
        ?<%= rs.getBigDecimal("amount") %></p>

    <p><strong>Payment:</strong>
        <%= rs.getString("payment_method") %>
        (<%= rs.getString("payment_status") %>)</p>

    <p><strong>Current Status:</strong>
        <%= status %></p>

    <% if (!"Cancelled".equals(status)) { %>

    <form action="UpdateOrderStatusServlet" method="post">

        <input type="hidden" name="bookingId"
               value="<%= id %>">

        <select name="status" required>
            <option value="Placed"
                <%= "Placed".equals(status) ? "selected" : "" %>>
                Placed
            </option>

            <option value="Ready"
                <%= "Ready".equals(status) ? "selected" : "" %>>
                Ready
            </option>

            <option value="Picked Up"
                <%= "Picked Up".equals(status) ? "selected" : "" %>>
                Picked Up
            </option>
        </select>

        <button type="submit">Update Status</button>

    </form>

    <% } %>

</div>

<%
            }
        }

    } catch (Exception e) {
        application.log("Admin dashboard error", e);
%>
    <p>Unable to load orders.</p>
<%
    }
%>

</body>
</html>
