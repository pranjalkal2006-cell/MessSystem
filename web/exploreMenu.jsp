
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>

<%!
    public String safe(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    Connection con = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Explore Menu - MessSystem</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            font-family: Arial, sans-serif;
            background: #fffaf0;
            color: #432300;
        }

        .navbar {
            background: white;
            padding: 18px 7%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 2px 10px rgba(0,0,0,.08);
            flex-wrap: wrap;
            gap: 15px;
        }

        .logo {
            color: #df2828;
            font-size: 25px;
            font-weight: bold;
            text-decoration: none;
        }

        .nav-links a {
            text-decoration: none;
            color: #432300;
            margin-left: 22px;
            font-weight: bold;
        }

        .nav-links a:hover,
        .nav-links a.active {
            color: #df2828;
        }

        .heading {
            text-align: center;
            padding: 45px 15px 25px;
        }

        .heading h1 {
            font-size: 34px;
            margin-bottom: 10px;
            color: #df2828;
        }

        .heading p {
            color: #777;
        }

        .filters {
            display: flex;
            justify-content: center;
            gap: 12px;
            flex-wrap: wrap;
            margin: 20px 15px 35px;
        }

        .filter-btn {
            padding: 11px 25px;
            border: 1px solid #df2828;
            background: white;
            color: #df2828;
            border-radius: 25px;
            cursor: pointer;
            font-weight: bold;
        }

        .filter-btn.active,
        .filter-btn:hover {
            background: #df2828;
            color: white;
        }

        .menu-container {
            max-width: 1150px;
            margin: auto;
            padding: 0 20px 50px;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(230px, 1fr));
            gap: 25px;
        }

        .food-card {
            background: white;
            border-radius: 15px;
            overflow: hidden;
            box-shadow: 0 5px 18px rgba(0,0,0,.09);
            transition: transform .2s;
        }

        .food-card:hover {
            transform: translateY(-5px);
        }

        .food-img {
            width: 100%;
            height: 185px;
            object-fit: cover;
            display: block;
        }

        .food-info {
            padding: 18px;
        }

        .food-info h3 {
            margin: 0 0 10px;
            font-size: 20px;
        }

        .food-type {
            font-size: 13px;
            font-weight: bold;
        }

        .food-type {
    display: inline-flex;
    align-items: center;
    gap: 7px;
    font-size: 13px;
    font-weight: bold;
}

.veg {
    color: #16843b;
}

.nonveg {
    color: #df2828;
}

.type-dot {
    width: 9px;
    height: 9px;
    border-radius: 50%;
    display: inline-block;
}

.veg .type-dot {
    background: #16843b;
}

.nonveg .type-dot {
    background: #df2828;
}

        .food-bottom {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 18px;
        }

        .price {
            font-size: 20px;
            font-weight: bold;
        }

        .book-btn {
            background: #df2828;
            color: white;
            padding: 10px 15px;
            border-radius: 8px;
            text-decoration: none;
            font-size: 14px;
            font-weight: bold;
        }

        .book-btn:hover {
            background: #b91f1f;
        }

        .empty-message {
            grid-column: 1 / -1;
            text-align: center;
            padding: 35px;
            color: #777;
        }

        footer {
            text-align: center;
            background: #432300;
            color: white;
            padding: 18px;
        }

        @media(max-width: 600px) {
            .navbar {
                justify-content: center;
            }

            .nav-links a {
                margin: 0 7px;
                font-size: 13px;
            }

            .heading h1 {
                font-size: 27px;
            }
        }
    </style>
</head>

<body>

<nav class="navbar">
    <a href="home.jsp" class="logo">MessSystem</a>

    <div class="nav-links">
        <a href="home.jsp">Home</a>
        <a href="exploreMenu.jsp" class="active">Explore Menu</a>
        <a href="MyOrders.jsp">My Orders</a>
        <a href="home.jsp#about">About</a>
    </div>
</nav>

<section class="heading">
    <h1>Explore Our Menu</h1>
    <p>Discover delicious meals prepared for you!</p>
</section>

<div class="filters">
    <button class="filter-btn active" onclick="filterMenu('all', this)">All</button>
    <button class="filter-btn" onclick="filterMenu('breakfast', this)">Breakfast</button>
    <button class="filter-btn" onclick="filterMenu('lunch', this)">Lunch</button>
    <button class="filter-btn" onclick="filterMenu('dinner', this)">Dinner</button>
</div>

<div class="menu-container">

<%
    boolean hasItems = false;

    try {
        con = DBConnection.getConnection();

        if (con != null) {
            String sql = "SELECT item_id, name, price, meal_type, veg_nonveg, image_name " +
                         "FROM menu_items ORDER BY item_id DESC";

            ps = con.prepareStatement(sql);
            rs = ps.executeQuery();

            while (rs.next()) {
                hasItems = true;

                int itemId = rs.getInt("item_id");
                String name = safe(rs.getString("name"));
                String meal = safe(rs.getString("meal_type")).toLowerCase();
                String type = safe(rs.getString("veg_nonveg"));
                String image = safe(rs.getString("image_name"));

                String typeClass = "Veg".equalsIgnoreCase(type) ? "veg" : "nonveg";
%>

    <div class="food-card" data-meal="<%= meal %>">

        <<%
String imagePath;

if (image != null && image.startsWith("food_")) {
    imagePath = request.getContextPath() + "/food-images/" + image;
} else {
    imagePath = request.getContextPath() + "/images/" + image;
}
%>

<img class="food-img"
     src="<%= imagePath %>"
     alt="<%= name %>"
     onerror="this.onerror=null;this.src='<%= request.getContextPath() %>/images/food-bg.jpg';">

        <div class="food-info">

            <h3><%= name %></h3>

            <span class="food-type <%= typeClass %>">
                <span class="type-dot"></span>
                <%= "veg".equalsIgnoreCase(type) ? "Veg" : "Non-Veg" %>
            </span>

            <div class="food-bottom">

                <span class="price">
                    &#8377;<%= rs.getBigDecimal("price") %>
                </span>

                <a class="book-btn"
                    href="home.jsp?item_id=<%= itemId %>&item_name=<%= java.net.URLEncoder.encode(rs.getString("name"), "UTF-8") %>&item_price=<%= rs.getBigDecimal("price") %>">
                    Book Now
                </a>

            </div>
        </div>
    </div>

<%
            }
        }

    } catch (Exception e) {
        application.log("Explore Menu error", e);
%>

    <div class="empty-message">
        Unable to load menu items. Please check the database connection and menu table.
    </div>

<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception e) {}
        try { if (ps != null) ps.close(); } catch (Exception e) {}
        try { if (con != null) con.close(); } catch (Exception e) {}
    }

    if (!hasItems) {
%>
    <div class="empty-message">
        <h3>No dishes available yet!</h3>
        <p>Please check back later.</p>
    </div>
<%
    }
%>

</div>

<footer>
    &copy; 2026 MessSystem | Fresh Meals, Happy Students
</footer>

<script>
    function filterMenu(meal, button) {
        var cards = document.getElementsByClassName("food-card");
        var buttons = document.getElementsByClassName("filter-btn");

        for (var i = 0; i < cards.length; i++) {
            if (meal === "all" || cards[i].getAttribute("data-meal") === meal) {
                cards[i].style.display = "block";
            } else {
                cards[i].style.display = "none";
            }
        }

        for (var j = 0; j < buttons.length; j++) {
            buttons[j].classList.remove("active");
        }

        button.classList.add("active");
    }
</script>

</body>
</html>
