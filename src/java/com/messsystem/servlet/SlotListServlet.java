
package com.messsystem.servlet;

import com.messsystem.util.DBConnection;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/SlotListServlet")
public class SlotListServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        response.setContentType("application/json;charset=UTF-8");

        int itemId = Integer.parseInt(
                request.getParameter("item_id"));

        try (Connection con = DBConnection.getConnection();
             PrintWriter out = response.getWriter()) {

            if (con == null) {
                response.setStatus(500);
                out.print("{\"error\":\"Database connection failed\"}");
                return;
            }

            String meal = null;

            String itemSql =
                "SELECT meal_type FROM menu_items WHERE item_id=?";

            try (PreparedStatement ps = con.prepareStatement(itemSql)) {
                ps.setInt(1, itemId);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        meal = rs.getString("meal_type");
                    }
                }
            }

            if (meal == null) {
                response.setStatus(404);
                out.print("{\"error\":\"Dish not found\"}");
                return;
            }

            String sql =
                "SELECT s.slot_id, s.start_time, s.end_time, s.capacity, " +
                "(SELECT COUNT(*) FROM mess_bookings b " +
                "WHERE b.slot_id=s.slot_id " +
                "AND b.booking_status IN ('Placed','Ready','Picked Up')) " +
                "AS booked " +
                "FROM mess_slots s WHERE s.meal_type=? " +
                "ORDER BY s.start_time";

            out.print("{\"slots\":[");

            boolean first = true;

            try (PreparedStatement ps = con.prepareStatement(sql)) {

                ps.setString(1, meal);

                try (ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        if (!first) {
                            out.print(",");
                        }

                        first = false;

                        int capacity = rs.getInt("capacity");
                        int booked = rs.getInt("booked");
                        int left = Math.max(0, capacity - booked);

                        Time start = rs.getTime("start_time");
                        Time end = rs.getTime("end_time");

                        String label =
                            start.toString().substring(0, 5)
                            + " - "
                            + end.toString().substring(0, 5);

                        out.print("{");
                        out.print("\"id\":" + rs.getInt("slot_id") + ",");
                        out.print("\"label\":\"" + label + "\",");
                        out.print("\"left\":" + left);
                        out.print("}");
                    }
                }
            }

            out.print("]}");

        } catch (Exception e) {
            response.setStatus(500);
            e.printStackTrace();
        }
    }
}
