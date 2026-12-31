package com.messsystem.servlet;

import com.messsystem.util.DBConnection;
import java.io.IOException;
import java.sql.*;
import java.util.*;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/SlotServlet")
public class SlotServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        int itemId = Integer.parseInt(request.getParameter("item_id"));

        try (Connection con = DBConnection.getConnection()) {

            // 1. Find the dish the student selected
            PreparedStatement ps = con.prepareStatement(
                "SELECT name, price, meal_type FROM menu_items WHERE item_id = ?");
            ps.setInt(1, itemId);
            ResultSet rs = ps.executeQuery();

            if (!rs.next()) {
                response.sendRedirect("home.jsp");
                return;
            }

            String mealType = rs.getString("meal_type");
            request.setAttribute("itemId", itemId);
            request.setAttribute("itemName", rs.getString("name"));
            request.setAttribute("itemPrice", rs.getInt("price"));
            request.setAttribute("mealType", mealType);

            // 2. Find the slots for that meal
            PreparedStatement ps2 = con.prepareStatement(
                "SELECT slot_id, start_time, end_time, max_capacity, current_count " +
                "FROM slots WHERE meal_type = ? ORDER BY start_time");
            ps2.setString(1, mealType);
            ResultSet rs2 = ps2.executeQuery();

            List<Map<String, Object>> slots = new ArrayList<>();
            while (rs2.next()) {
                Map<String, Object> s = new HashMap<>();
                s.put("slotId", rs2.getInt("slot_id"));
                s.put("start", rs2.getString("start_time").substring(0, 5));
                s.put("end", rs2.getString("end_time").substring(0, 5));
                s.put("left", rs2.getInt("max_capacity") - rs2.getInt("current_count"));
                slots.add(s);
            }
            request.setAttribute("slots", slots);

            // 3. Send everything to the page
            request.getRequestDispatcher("slots.jsp").forward(request, response);

        } catch (Exception e) {
            throw new ServletException(e);
        }
    }
}