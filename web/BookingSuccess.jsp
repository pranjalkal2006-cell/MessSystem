
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>

<%
    String id = request.getParameter("id");
    boolean found = false;

    String student = "";
    String dish = "";
    String slot = "";
    String payment = "";
    String paymentStatus = "";
    String status = "";
    String amount = "";

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    if (id != null && id.matches("[0-9]+")) {

        try {
            con = DBConnection.getConnection();

            if (con != null) {

                String sql =
                    "SELECT b.*, m.name, s.start_time, s.end_time " +
                    "FROM mess_bookings b " +
                    "JOIN menu_items m ON b.item_id=m.item_id " +
                    "JOIN mess_slots s ON b.slot_id=s.slot_id " +
                    "WHERE b.booking_id=?";

                ps = con.prepareStatement(sql);
                ps.setInt(1, Integer.parseInt(id));

                rs = ps.executeQuery();

                if (rs.next()) {

                    found = true;

                    student = rs.getString("student_name");
                    dish = rs.getString("name");

                    slot = rs.getTime("start_time").toString()
                        + " - " +
                        rs.getTime("end_time").toString();

                    payment = rs.getString("payment_method");
                    paymentStatus = rs.getString("payment_status");
                    status = rs.getString("booking_status");
                    amount = rs.getBigDecimal("amount").toString();
                }
            }

        } catch (Exception e) {
            application.log("Booking confirmation error", e);

        } finally {

            try {
                if (rs != null) rs.close();
            } catch (Exception e) {}

            try {
                if (ps != null) ps.close();
            } catch (Exception e) {}

            try {
                if (con != null) con.close();
            } catch (Exception e) {}
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Booking Confirmation - MessSystem</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #fff8e8;
            margin: 0;
            padding: 40px 15px;
            color: #432300;
        }

        .confirmation {
            max-width: 520px;
            margin: 30px auto;
            background: white;
            padding: 35px;
            border-radius: 18px;
            text-align: center;
            box-shadow: 0 8px 30px rgba(0,0,0,.12);
        }

        .success-icon {
            font-size: 65px;
            color: #219653;
        }

        h1 {
            color: #df2828;
        }

        .details {
            text-align: left;
            background: #fff8e8;
            padding: 20px;
            border-radius: 12px;
            margin-top: 25px;
            line-height: 2;
        }

        .home-btn {
            display: inline-block;
            margin-top: 25px;
            padding: 13px 25px;
            background: #df2828;
            color: white;
            border-radius: 30px;
            text-decoration: none;
        }

        .notice {
            color: #a35c00;
            font-size: 13px;
        }
    </style>
</head>

<body>

<div class="confirmation">

<% if (found) { %>

    <div class="success-icon">&#10004;</div>

    <h1>Your Slot is Confirmed!</h1>

    <p>Hello <strong><%= student %></strong>!</p>

    <p>Your meal reservation has been recorded.</p>

    <div class="details">

        <strong>Booking ID:</strong> MS<%= id %><br>

        <strong>Dish:</strong> <%= dish %><br>

        <strong>Pickup Time:</strong> <%= slot %><br>

        <strong>Payment:</strong> <%= payment %><br>

        <strong>Payment Status:</strong>
        <%= paymentStatus %><br>

        <strong>Order Status:</strong> <%= status %><br>

        <strong>Total Amount:</strong> &#8377;<%= amount %>

    </div>

    <% if ("ONLINE".equals(payment)) { %>
        <p class="notice">
            This is a demo online payment reservation.
            Payment has not been verified.
        </p>
    <% } %>

    <p>Thank you for choosing MessSystem!</p>

<% } else { %>

    <h1>Booking Not Found</h1>
    <p>Please check your booking ID.</p>

<% } %>

<a href="home.jsp" class="home-btn">Back to Home</a>

</div>

</body>
</html>
