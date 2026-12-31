
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>

<%
    String mobile = request.getParameter("mobile");
    boolean searched = mobile != null && mobile.matches("[0-9]{10}");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Orders - MessSystem</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #fff8e8;
            margin: 0;
            padding: 30px 15px;
            color: #432300;
        }

        .container { max-width: 900px; margin: auto; }

        h1 { color: #df2828; text-align: center; }

        .search-box, .order-card {
            background: white;
            padding: 22px;
            border-radius: 14px;
            margin: 20px 0;
            box-shadow: 0 4px 15px rgba(0,0,0,.08);
        }

        input {
            padding: 12px;
            width: 65%;
            max-width: 300px;
            border: 1px solid #ccc;
            border-radius: 8px;
        }

        button {
            padding: 12px 20px;
            background: #df2828;
            color: white;
            border: none;
            border-radius: 8px;
            cursor: pointer;
        }

        .cancel { background: #a92323; }
        .status { font-weight: bold; color: #168344; }
        .cancelled { color: #df2828; }
        .home { color: #df2828; }
    </style>
</head>

<body>
<div class="container">

    <h1>My Orders</h1>

    <div class="search-box">
        <form action="MyOrders.jsp" method="get">
            <label>Enter your registered mobile number</label>
            <br><br>

            <input type="tel" name="mobile"
                   pattern="[0-9]{10}"
                   maxlength="10"
                   value="<%= searched ? mobile : "" %>"
                   placeholder="10-digit mobile number"
                   required>

            <button type="submit">View Orders</button>
        </form>
    </div>

    <% if ("1".equals(request.getParameter("cancelled"))) { %>
        <p style="color:green;text-align:center;">
            Your booking has been cancelled.
        </p>
    <% } %>

    <% if ("cancel".equals(request.getParameter("error"))) { %>
        <p style="color:red;text-align:center;">
            This booking cannot be cancelled because its status is not Placed.
        </p>
    <% } %>

    <% if (searched) { %>

        <h2>Your Booking History</h2>

        <%
            boolean hasOrders = false;
            Connection con = null;
            PreparedStatement ps = null;
            ResultSet rs = null;

            try {
                con = DBConnection.getConnection();

                if (con == null) {
                    throw new SQLException("Database connection failed.");
                }

                String sql =
                    "SELECT b.*, m.name, s.start_time, s.end_time " +
                    "FROM mess_bookings b " +
                    "JOIN menu_items m ON b.item_id=m.item_id " +
                    "JOIN mess_slots s ON b.slot_id=s.slot_id " +
                    "WHERE b.mobile=? ORDER BY b.booking_date DESC";

                ps = con.prepareStatement(sql);
                ps.setString(1, mobile);

                rs = ps.executeQuery();

                while (rs.next()) {
                    hasOrders = true;

                    int bookingId = rs.getInt("booking_id");
                    String status = rs.getString("booking_status");
                    if (status == null) status = "";
        %>

        <div class="order-card">

            <h3>Booking #MS<%= bookingId %></h3>

            <p><strong>Student:</strong>
                <%= rs.getString("student_name") %></p>

            <p><strong>Dish:</strong>
                <%= rs.getString("name") %></p>

            <p><strong>Pickup:</strong>
                <%= rs.getTime("start_time") %> -
                <%= rs.getTime("end_time") %></p>

            <p><strong>Amount:</strong>
                &#8377;<%= rs.getBigDecimal("amount") %></p>

            <p><strong>Payment:</strong>
                <%= rs.getString("payment_method") %></p>

            <p><strong>Payment status:</strong>
                <%= rs.getString("payment_status") %></p>

            <p><strong>Order status:</strong>
                <span class="<%= "Cancelled".equalsIgnoreCase(status)
                    ? "cancelled" : "status" %>">
                    <%= status %>
                </span>
            </p>

            <% if ("Placed".equalsIgnoreCase(status)) { %>

                <form action="CancelBookingServlet" method="post"
                      onsubmit="return confirm('Are you sure you want to cancel this booking?');">

                    <input type="hidden" name="bookingId"
                           value="<%= bookingId %>">

                    <input type="hidden" name="mobile"
                           value="<%= mobile %>">

                    <button class="cancel" type="submit">
                        Cancel Booking
                    </button>
                </form>

            <% } %>

        </div>

        <%
                }

            } catch (Exception e) {
                application.log("Order history error", e);
        %>

            <p style="color:red;">
                Unable to load orders. Please check the server log.
            </p>

        <%
            } finally {
                try { if (rs != null) rs.close(); } catch (Exception e) { }
                try { if (ps != null) ps.close(); } catch (Exception e) { }
                try { if (con != null) con.close(); } catch (Exception e) { }
            }

            if (!hasOrders) {
        %>

            <p>No bookings found for this mobile number.</p>

        <% } %>

    <% } %>

    <p style="text-align:center;">
        <a href="home.jsp" class="home">Back to Home</a>
    </p>

</div>
</body>
</html>
