
package com.messsystem.servlet;

import com.messsystem.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CancelBookingServlet")
public class CancelBookingServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("bookingId");
        String mobile = request.getParameter("mobile");

        if (id == null || mobile == null
                || !id.matches("[0-9]+")
                || !mobile.matches("[0-9]{10}")) {

            response.sendRedirect("MyOrders.jsp?error=invalid");
            return;
        }

        Connection con = null;

        try {

            con = DBConnection.getConnection();
            con.setAutoCommit(false);

            String sql =
                "SELECT booking_status FROM mess_bookings " +
                "WHERE booking_id=? AND mobile=? FOR UPDATE";

            String currentStatus = null;
            int slotId = -1;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setInt(1, Integer.parseInt(id));
                ps.setString(2, mobile);

                try (ResultSet rs = ps.executeQuery()) {

                    if (rs.next()) {
                        currentStatus = rs.getString("booking_status");
                    }
                }
            }

            if (!"Placed".equals(currentStatus)) {
                con.rollback();
                response.sendRedirect("MyOrders.jsp?mobile="
                        + mobile + "&error=cancel");
                return;
            }

            String update =
                "UPDATE mess_bookings SET booking_status='Cancelled' " +
                "WHERE booking_id=? AND mobile=? AND booking_status='Placed'";

            try (PreparedStatement ps = con.prepareStatement(update)) {

                ps.setInt(1, Integer.parseInt(id));
                ps.setString(2, mobile);

                if (ps.executeUpdate() != 1) {
                    throw new SQLException("Cancellation failed");
                }
            }

            con.commit();

            response.sendRedirect(
                "MyOrders.jsp?mobile=" + mobile + "&cancelled=1");

        } catch (Exception e) {

            if (con != null) {
                try {
                    con.rollback();
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }

            e.printStackTrace();
            response.sendRedirect("MyOrders.jsp?error=failed");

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
