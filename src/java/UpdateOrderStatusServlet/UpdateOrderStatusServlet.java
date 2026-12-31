
package com.messsystem.servlet;

import com.messsystem.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/UpdateOrderStatusServlet")
public class UpdateOrderStatusServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String id = request.getParameter("bookingId");
        String status = request.getParameter("status");

        if (id == null || !id.matches("[0-9]+")
                || status == null
                || !("Placed".equals(status)
                || "Ready".equals(status)
                || "Picked Up".equals(status))) {

            response.sendRedirect("AdminOrders.jsp");
            return;
        }

        String sql =
            "UPDATE mess_bookings SET booking_status=? " +
            "WHERE booking_id=? AND booking_status<>'Cancelled'";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, Integer.parseInt(id));

            ps.executeUpdate();

            response.sendRedirect("AdminOrders.jsp?updated=1");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("AdminOrders.jsp?error=1");
        }
    }
}
