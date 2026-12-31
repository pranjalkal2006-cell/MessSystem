```jsp
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("role") == null ||
        !"admin".equalsIgnoreCase(session.getAttribute("role").toString())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>MessSystem | Admin Dashboard</title>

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

        .sidebar {
            width: 245px;
            height: 100vh;
            background: #292d32;
            position: fixed;
            left: 0;
            top: 0;
            padding: 25px 15px;
            color: white;
        }

        .logo {
            font-size: 23px;
            font-weight: bold;
            color: #ff9f43;
            padding: 10px 15px 35px;
        }

        .sidebar p {
            color: #aaa;
            font-size: 12px;
            padding: 15px;
            text-transform: uppercase;
        }

        .sidebar a {
            display: block;
            color: #ddd;
            text-decoration: none;
            padding: 14px 15px;
            border-radius: 7px;
            margin-bottom: 7px;
            font-size: 14px;
        }

        .sidebar a:hover,
        .sidebar a.active {
            background: #e85d04;
            color: white;
        }

        .main {
            margin-left: 245px;
            padding: 30px;
        }

        .topbar {
            background: white;
            padding: 20px 25px;
            border-radius: 10px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px #e5e5e5;
        }

        .topbar h2 {
            font-size: 22px;
        }

        .admin-label {
            background: #fff0df;
            color: #d9480f;
            padding: 10px 16px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: bold;
        }

        .welcome {
            margin: 30px 0 25px;
        }

        .welcome h1 {
            font-size: 27px;
            margin-bottom: 8px;
        }

        .welcome p {
            color: #777;
        }

        .section-title {
            margin: 30px 0 18px;
            font-size: 19px;
        }

        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 20px;
        }

        .card {
            background: white;
            padding: 24px;
            border-radius: 12px;
            box-shadow: 0 2px 12px #e8e8e8;
            border-left: 4px solid #e85d04;
        }

        .card-icon {
            font-size: 28px;
            margin-bottom: 15px;
        }

        .card h3 {
            font-size: 17px;
            margin-bottom: 10px;
        }

        .card p {
            color: #777;
            font-size: 13px;
            line-height: 1.6;
            min-height: 42px;
        }

        .card a {
            display: inline-block;
            margin-top: 17px;
            background: #e85d04;
            color: white;
            text-decoration: none;
            padding: 10px 17px;
            border-radius: 6px;
            font-size: 13px;
        }

        .card a:hover {
            background: #c94b00;
        }

        .logout {
            color: #d9480f;
            text-decoration: none;
            font-weight: bold;
            font-size: 14px;
        }

        .footer {
            text-align: center;
            color: #999;
            margin-top: 45px;
            font-size: 12px;
        }

        @media(max-width: 700px) {
            .sidebar {
                width: 180px;
            }

            .main {
                margin-left: 180px;
                padding: 15px;
            }
        }
    </style>
</head>

<body>

<div class="sidebar">
    <div class="logo">🍽 MessSystem</div>

    <p>Main Menu</p>

    <a href="admin.jsp" class="active">▣ Dashboard</a>
    <a href="addMenuItem.jsp">＋ Add Menu Item</a>
    <a href="manageMenu.jsp">☷ Manage Menu</a>
    <a href="manageSlots.jsp">◷ Manage Slots</a>
    <a href="manageBookings.jsp">▤ Manage Bookings</a>

    <p>Account</p>
    <a href="LogoutServlet">↪ Logout</a>
</div>

<div class="main">

    <div class="topbar">
        <h2>Admin Dashboard</h2>
        <span class="admin-label">Administrator</span>
    </div>

    <div class="welcome">
        <h1>Welcome, <%= session.getAttribute("userName") %>!</h1>
        <p>Manage your mess operations from one place.</p>
    </div>

    <h2 class="section-title">Management Overview</h2>

    <div class="cards">

        <div class="card">
            <div class="card-icon">🍛</div>
            <h3>Add Menu Item</h3>
            <p>Add new food items, prices and images to your menu.</p>
            <a href="addMenuItem.jsp">Open Page →</a>
        </div>

        <div class="card">
            <div class="card-icon">📋</div>
            <h3>Manage Menu</h3>
            <p>View and manage all available food items.</p>
            <a href="manageMenu.jsp">Open Page →</a>
        </div>

        <div class="card">
            <div class="card-icon">⏰</div>
            <h3>Manage Slots</h3>
            <p>Manage breakfast, lunch and dinner pickup slots.</p>
            <a href="manageSlots.jsp">Open Page →</a>
        </div>

        <div class="card">
            <div class="card-icon">🧾</div>
            <h3>Manage Bookings</h3>
            <p>View student bookings and update order status.</p>
            <a href="manageBookings.jsp">Open Page →</a>
        </div>

    </div>

    <div class="footer">
        © 2026 MessSystem. All Rights Reserved.
    </div>

</div>

</body>
</html>
```