
package com.messsystem.servlet;

import com.messsystem.util.DBConnection;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/BookingServlet")
public class BookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("studentName");
        String mobile = request.getParameter("mobile");
        String method = request.getParameter("paymentMethod");

        int itemId;
        int slotId;

        try {
            itemId = Integer.parseInt(request.getParameter("itemId"));
            slotId = Integer.parseInt(request.getParameter("slotId"));
        } catch (Exception e) {
            response.sendRedirect("home.jsp?error=invalid");
            return;
        }

        if (name == null || name.trim().isEmpty()
                || mobile == null
                || !mobile.matches("[0-9]{10}")
                || !("ONLINE".equals(method)
                || "CASH_BEFORE".equals(method)
                || "CASH_AFTER".equals(method))) {

            response.sendRedirect("home.jsp?error=details");
            return;
        }

        Connection con = null;

        try {

            con = DBConnection.getConnection();

            if (con == null) {
                throw new SQLException("Database connection failed");
            }

            con.setAutoCommit(false);

            // Lock the selected slot to prevent overbooking.
            String slotSql =
                "SELECT capacity, meal_type FROM mess_slots " +
                "WHERE slot_id=? FOR UPDATE";

            int capacity;
            String slotMeal;

            try (PreparedStatement ps = con.prepareStatement(slotSql)) {

                ps.setInt(1, slotId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new SQLException("Slot not found");
                    }

                    capacity = rs.getInt("capacity");
                    slotMeal = rs.getString("meal_type");
                }
            }

            // Get selected dish details.
            String itemSql =
                "SELECT name, price, meal_type FROM menu_items " +
                "WHERE item_id=?";

            BigDecimal price;
            String itemMeal;

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {

                ps.setInt(1, itemId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        throw new SQLException("Dish not found");
                    }

                    price = rs.getBigDecimal("price");
                    itemMeal = rs.getString("meal_type");
                }
            }

            if (!slotMeal.equalsIgnoreCase(itemMeal)) {
                throw new SQLException("Invalid meal slot");
            }

            // Count bookings for this slot.
            String countSql =
                "SELECT COUNT(*) FROM mess_bookings " +
                "WHERE slot_id=? " +
                "AND booking_status IN ('Placed','Ready','Picked Up')";

            int booked = 0;

            try (PreparedStatement ps = con.prepareStatement(countSql)) {

                ps.setInt(1, slotId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        booked = rs.getInt(1);
                    }
                }
            }

            if (booked >= capacity) {
                con.rollback();
                response.sendRedirect("home.jsp?error=full");
                return;
            }

            String paymentStatus =
                "ONLINE".equals(method) ? "DEMO_PENDING" : "PENDING";

            String insertSql =
                "INSERT INTO mess_bookings " +
                "(student_name,mobile,item_id,slot_id,amount," +
                "payment_method,payment_status,booking_status) " +
                "VALUES (?,?,?,?,?,?,?,'Placed')";

            int bookingId;

            try (PreparedStatement ps = con.prepareStatement(
                    insertSql, Statement.RETURN_GENERATED_KEYS)) {

                ps.setString(1, name.trim());
                ps.setString(2, mobile);
                ps.setInt(3, itemId);
                ps.setInt(4, slotId);
                ps.setBigDecimal(5, price);
                ps.setString(6, method);
                ps.setString(7, paymentStatus);

                ps.executeUpdate();

                try (ResultSet rs = ps.getGeneratedKeys()) {

                    if (!rs.next()) {
                        throw new SQLException("Booking ID not generated");
                    }

                    bookingId = rs.getInt(1);
                }
            }

            con.commit();

            response.sendRedirect(
                "BookingSuccess.jsp?id=" + bookingId);

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            e.printStackTrace();

            response.sendRedirect("home.jsp?error=failed");

        } finally {

            if (con != null) {
                try {
                    con.setAutoCommit(true);
                    con.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
