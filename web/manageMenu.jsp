
<%@page import="java.sql.*"%>
<%@page import="com.messsystem.util.DBConnection"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if (session.getAttribute("role") == null ||
        !"admin".equalsIgnoreCase(session.getAttribute("role").toString())) {
        response.sendRedirect("login.jsp");
        return;
    }

    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    String errorMessage = null;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Manage Menu | MessSystem</title>

    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        body {
            background: #f5f6fa;
            color: #333;
        }

        .header {
            background: #292d32;
            color: white;
            padding: 22px 35px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .header h2 {
            color: #ff9f43;
        }

        .header a {
            color: white;
            text-decoration: none;
        }

        .container {
            padding: 35px;
        }

        .top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 25px;
        }

        .top p {
            color: #777;
            margin-top: 7px;
        }

        .add-btn {
            background: #e85d04;
            color: white;
            text-decoration: none;
            padding: 12px 18px;
            border-radius: 6px;
        }

        .table-box {
            background: white;
            padding: 20px;
            border-radius: 10px;
            box-shadow: 0 2px 12px #e5e5e5;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 15px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }

        th {
            background: #fff0df;
            color: #c94b00;
        }

        .food-img {
            width: 65px;
            height: 55px;
            object-fit: cover;
            border-radius: 7px;
        }

        .type {
            padding: 6px 10px;
            border-radius: 15px;
            font-size: 12px;
            background: #eee;
        }

        .empty {
            text-align: center;
            padding: 35px;
            color: #777;
        }

        .error {
            color: #c0392b;
            margin-bottom: 15px;
        }
    </style>
</head>

<body>

<div class="header">
    <h2>🍽 MessSystem</h2>
    <a href="admin.jsp">← Back to Dashboard</a>
</div>

<div class="container">

    <div class="top">
        <div>
            <h1>Manage Menu</h1>
            <p>View all food items added to your mess menu.</p>
        </div>

        <a href="addMenuItem.jsp" class="add-btn">+ Add Menu Item</a>
    </div>

    <div class="table-box">

        <% 
            try {
                con = DBConnection.getConnection();

                if (con == null) {
                    errorMessage = "Unable to connect to the database.";
                } else {
                    String sql = "SELECT item_id, name, price, veg_nonveg, "
                               + "meal_type, image_name FROM menu_items "
                               + "ORDER BY item_id DESC";

                    ps = con.prepareStatement(sql);
                    rs = ps.executeQuery();
                }
            } catch (Exception e) {
                e.printStackTrace();
                errorMessage = "Error loading menu: " + e.getMessage();
            }
        %>

        <% if (errorMessage != null) { %>

            <p class="error"><%= errorMessage %></p>

        <% } else { %>

            <table>
                <tr>
                    <th>ID</th>
                    <th>Image</th>
                    <th>Food Name</th>
                    <th>Price</th>
                    <th>Category</th>
                    <th>Meal</th>
                </tr>

                <%
                    boolean found = false;

                    try {
                        while (rs != null && rs.next()) {
                            found = true;

                            String imageName = rs.getString("image_name");
                            String imagePath = request.getContextPath()
                                    + "/images/" + imageName;

                            if (imageName != null &&
                                imageName.startsWith("food_")) {
                                imagePath = request.getContextPath()
                                        + "/food-images/" + imageName;
                            }
                %>

                <tr>
                    <td><%= rs.getInt("item_id") %></td>

                    <td>
                        <% if (imageName != null && !imageName.trim().isEmpty()) { %>
                            <img src="<%= imagePath %>" class="food-img"
                                 alt="Food image"
                                 onerror="this.style.display='none';">
                        <% } else { %>
                            No image
                        <% } %>
                    </td>

                    <td><%= rs.getString("name") %></td>

                    <td>₹<%= rs.getInt("price") %></td>

                    <td>
                        <span class="type">
                            <%= rs.getString("veg_nonveg") %>
                        </span>
                    </td>

                    <td><%= rs.getString("meal_type") %></td>
                </tr>

                <%
                        }

                        if (!found) {
                %>
                    <tr>
                        <td colspan="6" class="empty">
                            No menu items found. Add your first food item!
                        </td>
                    </tr>
                <%
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                %>

            </table>

        <% } %>

    </div>
</div>

<%
    try {
        if (rs != null) rs.close();
        if (ps != null) ps.close();
        if (con != null) con.close();
    } catch (Exception e) {
        e.printStackTrace();
    }
%>

</body>
</html>
