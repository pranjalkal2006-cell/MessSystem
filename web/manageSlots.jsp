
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
    <title>Manage Slots | MessSystem</title>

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

        .header h2 { color: #ff9f43; }

        .header a {
            color: white;
            text-decoration: none;
        }

        .container { padding: 30px; }

        .top {
            display: flex;
            justify-content: space-between;
            margin-bottom: 25px;
        }

        .top p {
            color: #777;
            margin-top: 7px;
        }

        .form-box, .table-box {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 12px #e5e5e5;
            margin-bottom: 25px;
        }

        h3 { margin-bottom: 20px; }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 15px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-size: 13px;
            font-weight: bold;
        }

        input, select {
            width: 100%;
            padding: 11px;
            border: 1px solid #ddd;
            border-radius: 6px;
        }

        button {
            border: none;
            cursor: pointer;
            padding: 10px 15px;
            border-radius: 5px;
            color: white;
            font-weight: bold;
        }

        .add-btn { background: #e85d04; margin-top: 20px; }
        .edit-btn { background: #2874a6; }
        .delete-btn { background: #c0392b; }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        th, td {
            padding: 14px;
            text-align: left;
            border-bottom: 1px solid #eee;
        }

        th {
            background: #fff0df;
            color: #c94b00;
        }

        .actions {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .message {
            padding: 12px;
            margin-bottom: 18px;
            border-radius: 6px;
        }

        .success {
            background: #e8f8ee;
            color: #218838;
        }

        .error {
            background: #fdecea;
            color: #c0392b;
        }

        .empty {
            text-align: center;
            color: #777;
            padding: 25px;
        }

        .edit-form {
            display: none;
            background: #fff8ef;
            padding: 12px;
            margin-top: 10px;
            border-radius: 6px;
            min-width: 230px;
        }

        .edit-form input, .edit-form select {
            margin-bottom: 8px;
        }

        @media(max-width: 850px) {
            .form-grid { grid-template-columns: repeat(2, 1fr); }
            .container { padding: 15px; }
        }
    </style>

    <script>
        function editSlot(id) {
            var form = document.getElementById("edit-" + id);
            form.style.display =
                form.style.display === "block" ? "none" : "block";
        }

        function confirmDelete() {
            return confirm("Are you sure you want to delete this slot?");
        }
    </script>
</head>

<body>

<div class="header">
    <h2>🍽 MessSystem</h2>
    <a href="admin.jsp">← Back to Dashboard</a>
</div>

<div class="container">

    <div class="top">
        <div>
            <h1>Manage Slots</h1>
            <p>Add, update and manage breakfast, lunch and dinner slots.</p>
        </div>
    </div>

    <% if ("1".equals(request.getParameter("success"))) { %>
        <div class="message success">
            Operation completed successfully!
        </div>
    <% } %>

    <% if ("1".equals(request.getParameter("error"))) { %>
        <div class="message error">
            Operation failed. Check the server log and database.
            The slot may be linked to an existing booking.
        </div>
    <% } %>

    <!-- ADD SLOT FORM -->

    <div class="form-box">
        <h3>＋ Add New Slot</h3>

        <form action="ManageSlotsServlet" method="post">

            <input type="hidden" name="action" value="add">

            <div class="form-grid">

                <div>
                    <label>Meal Type</label>
                    <select name="meal_type" required>
                        <option value="">Select Meal</option>
                        <option value="breakfast">Breakfast</option>
                        <option value="lunch">Lunch</option>
                        <option value="dinner">Dinner</option>
                    </select>
                </div>

                <div>
                    <label>Start Time</label>
                    <input type="time" name="start_time" required>
                </div>

                <div>
                    <label>End Time</label>
                    <input type="time" name="end_time" required>
                </div>

                <div>
                    <label>Capacity</label>
                    <input type="number" name="capacity"
                           min="1" required placeholder="30">
                </div>

            </div>

            <button type="submit" class="add-btn">Add Slot</button>

        </form>
    </div>

    <!-- EXISTING SLOTS -->

    <div class="table-box">

        <h3>Existing Slots</h3>

        <%
            try {
                con = DBConnection.getConnection();

                if (con == null) {
                    errorMessage = "Database connection failed.";
                } else {
                    String sql = "SELECT slot_id, meal_type, start_time, "
                               + "end_time, capacity FROM mess_slots "
                               + "ORDER BY meal_type, start_time";

                    ps = con.prepareStatement(sql);
                    rs = ps.executeQuery();
                }

            } catch (Exception e) {
                e.printStackTrace();
                errorMessage = "Unable to load slots: " + e.getMessage();
            }
        %>

        <% if (errorMessage != null) { %>

            <p class="message error"><%= errorMessage %></p>

        <% } else { %>

            <table>
                <tr>
                    <th>ID</th>
                    <th>Meal</th>
                    <th>Start Time</th>
                    <th>End Time</th>
                    <th>Capacity</th>
                    <th>Actions</th>
                </tr>

                <%
                    boolean found = false;

                    try {
                        while (rs != null && rs.next()) {
                            found = true;

                            int id = rs.getInt("slot_id");
                            String meal = rs.getString("meal_type");
                            String start = rs.getTime("start_time").toString();
                            String end = rs.getTime("end_time").toString();
                            int capacity = rs.getInt("capacity");
                %>

                <tr>
                    <td><%= id %></td>
                    <td><%= meal %></td>
                    <td><%= start %></td>
                    <td><%= end %></td>
                    <td><%= capacity %></td>

                    <td>
                        <div class="actions">

                            <button type="button" class="edit-btn"
                                    onclick="editSlot(<%= id %>)">
                                Edit
                            </button>

                            <form action="ManageSlotsServlet" method="post"
                                  onsubmit="return confirmDelete();">

                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="slot_id" value="<%= id %>">

                                <button type="submit" class="delete-btn">
                                    Delete
                                </button>
                            </form>

                        </div>

                        <div class="edit-form" id="edit-<%= id %>">

                            <form action="ManageSlotsServlet" method="post">

                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="slot_id" value="<%= id %>">

                                <label>Meal Type</label>
                                <select name="meal_type" required>
                                    <option value="breakfast"
                                        <%= "breakfast".equals(meal) ? "selected" : "" %>>
                                        Breakfast
                                    </option>

                                    <option value="lunch"
                                        <%= "lunch".equals(meal) ? "selected" : "" %>>
                                        Lunch
                                    </option>

                                    <option value="dinner"
                                        <%= "dinner".equals(meal) ? "selected" : "" %>>
                                        Dinner
                                    </option>
                                </select>

                                <label>Start Time</label>
                                <input type="time" name="start_time"
                                       value="<%= start.substring(0, 5) %>" required>

                                <label>End Time</label>
                                <input type="time" name="end_time"
                                       value="<%= end.substring(0, 5) %>" required>

                                <label>Capacity</label>
                                <input type="number" name="capacity"
                                       value="<%= capacity %>" min="1" required>

                                <button type="submit" class="edit-btn">
                                    Save Changes
                                </button>

                            </form>
                        </div>

                    </td>
                </tr>

                <%
                        }

                        if (!found) {
                %>
                    <tr>
                        <td colspan="6" class="empty">
                            No slots found. Add your first slot above.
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
