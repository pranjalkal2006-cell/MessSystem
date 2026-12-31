<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>

<%
    HttpSession adminSession = request.getSession(false);

    if (adminSession == null ||
        !"admin".equalsIgnoreCase(String.valueOf(adminSession.getAttribute("role")))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <title>Manage Bookings - MessSystem</title>

    <style>
        
body {
    margin: 0;
    padding: 35px;
    font-family: "Segoe UI", Arial, sans-serif;
    background: #f4f6fa;
    color: #252b36;
}

.back {
    display: inline-block;
    margin-bottom: 25px;
    color: #e87516;
    text-decoration: none;
    font-weight: 600;
    font-size: 14px;
}

h1 {
    font-size: 30px;
    margin: 0 0 8px;
    color: #202938;
}

.subtitle {
    color: #7b8494;
    margin-bottom: 28px;
    font-size: 15px;
}

.table-container {
    background: #ffffff;
    padding: 22px;
    border-radius: 14px;
    overflow-x: auto;
    box-shadow: 0 4px 18px rgba(30, 41, 59, 0.07);
    border: 1px solid #e9edf3;
}

table {
    width: 100%;
    border-collapse: collapse;
    min-width: 1200px;
}

th {
    background: #202938;
    color: #ffffff;
    padding: 16px 13px;
    text-align: left;
    font-size: 13px;
    font-weight: 600;
    white-space: nowrap;
}

td {
    padding: 16px 13px;
    border-bottom: 1px solid #edf0f4;
    font-size: 13px;
    color: #4b5565;
    vertical-align: middle;
}

tr:hover td {
    background: #fffaf4;
}

select {
    padding: 9px 10px;
    border: 1px solid #dce1e8;
    border-radius: 7px;
    background: #ffffff;
    color: #303846;
    font-size: 13px;
    cursor: pointer;
}

button {
    background: #f28c28;
    color: white;
    border: none;
    padding: 10px 17px;
    border-radius: 7px;
    font-weight: 600;
    font-size: 13px;
    cursor: pointer;
    transition: 0.2s;
}

button:hover {
    background: #df7410;
    transform: translateY(-1px);
}

.message {
    padding: 14px 18px;
    background: #e9f8ef;
    color: #217744;
    border: 1px solid #c9edd6;
    border-radius: 9px;
    margin-bottom: 20px;
    font-size: 14px;
}

.empty {
    text-align: center;
    padding: 30px;
    color: #8992a1;
}

    </style>
</head>

<body>

<a class="back" href="admin.jsp">← Back to Dashboard</a>

<h1>Manage Bookings</h1>
<p class="subtitle">View and manage all student food bookings.</p>

<% if ("1".equals(request.getParameter("success"))) { %>
    <div class="message">Booking status updated successfully!</div>
<% } else if ("1".equals(request.getParameter("error"))) { %>
    <div class="message">Unable to update booking status. Please try again.</div>
<% } %>

<div class="table-container">

<table>
    <tr>
        <th>Booking ID</th>
        <th>Student Name</th>
        <th>Mobile</th>
        <th>Food Item</th>
        <th>Meal</th>
        <th>Pickup Slot</th>
        <th>Amount</th>
        <th>Payment Method</th>
        <th>Payment Status</th>
        <th>Booking Date</th>
        <th>Booking Status</th>
        <th>Action</th>
    </tr>

<%
    try {
        con = DBConnection.getConnection();

        if (con == null) {
            throw new Exception("Database connection failed.");
        }

        String sql = "SELECT b.booking_id, b.student_name, b.mobile, " +
                     "m.name AS food_name, s.meal_type, s.start_time, " +
                     "s.end_time, b.amount, b.payment_method, " +
                     "b.payment_status, b.booking_date, b.booking_status " +
                     "FROM mess_bookings b " +
                     "LEFT JOIN menu_items m ON b.item_id = m.item_id " +
                     "LEFT JOIN mess_slots s ON b.slot_id = s.slot_id " +
                     "ORDER BY b.booking_date DESC";

        ps = con.prepareStatement(sql);
        rs = ps.executeQuery();

        boolean hasBookings = false;

        while (rs.next()) {
            hasBookings = true;

            String currentStatus = rs.getString("booking_status");
%>

    <tr>
        <td><%= rs.getInt("booking_id") %></td>
        <td><%= rs.getString("student_name") %></td>
        <td><%= rs.getString("mobile") %></td>
        <td><%= rs.getString("food_name") == null ? "Item unavailable" : rs.getString("food_name") %></td>
        <td><%= rs.getString("meal_type") == null ? "-" : rs.getString("meal_type") %></td>
        <td>
            <%= rs.getString("start_time") == null ? "-" : rs.getString("start_time") %>
            -
            <%= rs.getString("end_time") == null ? "-" : rs.getString("end_time") %>
        </td>
        <td>&#8377;<%= rs.getBigDecimal("amount") %></td>
        <td><%= rs.getString("payment_method") %></td>
        <td><%= rs.getString("payment_status") %></td>
        <td><%= rs.getTimestamp("booking_date") %></td>

        <form action="<%= request.getContextPath() %>/ManageBookingServlet" method="post">
            <input type="hidden" name="booking_id"
                   value="<%= rs.getInt("booking_id") %>">

            <td>
                <select name="booking_status" required>
                    <option value="Placed" <%= "Placed".equals(currentStatus) ? "selected" : "" %>>Placed</option>
                    <option value="Ready" <%= "Ready".equals(currentStatus) ? "selected" : "" %>>Ready</option>
                    <option value="Picked Up" <%= "Picked Up".equals(currentStatus) ? "selected" : "" %>>Picked Up</option>
                    <option value="Cancelled" <%= "Cancelled".equals(currentStatus) ? "selected" : "" %>>Cancelled</option>
                </select>
            </td>

            <td>
                <button type="submit">Update</button>
            </td>
        </form>
    </tr>

<%
        }

        if (!hasBookings) {
%>
    <tr>
        <td colspan="12" class="empty">No bookings found.</td>
    </tr>
<%
        }

    } catch (Exception e) {
        e.printStackTrace();
%>
    <tr>
        <td colspan="12" class="empty">
            Unable to load bookings. Check the server log.
        </td>
    </tr>
<%
    } finally {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (con != null) con.close();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
%>

</table>
</div>

</body>
</html>
