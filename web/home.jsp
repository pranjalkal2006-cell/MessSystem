<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.messsystem.util.DBConnection" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>MessSystem - Order Your Meal</title>
    <link rel="stylesheet" type="text/css" href="home.css">
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;500;700;800&display=swap" rel="stylesheet">
</head>
<body>

    <!-- HERO SECTION -->
    <section class="hero">
        <div class="overlay"></div>
        <div class="hero-content">
            <h1>Skip the Queue. <span>Savor the Meal.</span></h1>
            <p class="tagline">Pre-order your favorite mess food, pick your slot, walk in & pick up.</p>
            <a href="addMenuItem.jsp" class="hero-btn">
                Add Menu Item
            </a>
            <a href="MyOrders.jsp" class="hero-btn">
                My Orders
            </a>
            <a href="exploreMenu.jsp" class="hero-btn">
                Explore Menu →
            </a>
        </div>
    </section>

    <!-- QUOTE STRIP -->
    <section class="quote-strip">
        <p id="rotating-quote">"Good food is the foundation of genuine happiness."</p>
    </section>

    <!-- MENU SECTION -->
    
    <!-- MENU SECTION -->
    <section class="gallery">
        <h2>What's Cooking Today</h2>

        <div class="meal-tabs">
            <button class="tab-btn active" onclick="showTab('breakfast', this)">Breakfast</button>
            <button class="tab-btn" onclick="showTab('lunch', this)">Lunch</button>
            <button class="tab-btn" onclick="showTab('dinner', this)">Dinner</button>       
        </div>

        <%
            String[] meals = {"breakfast", "lunch", "dinner"};

            for (String meal : meals) {
                Connection con = null;
                PreparedStatement ps = null;
                ResultSet rs = null;
                boolean hasItems = false;
        %>

            <div id="<%= meal %>" class="meal-panel"
                 style="display:<%= meal.equals("breakfast") ? "grid" : "none" %>;">
                <%
                    try {
                        con = DBConnection.getConnection();

                        if (con == null) {
                            out.println("<p class='no-items'>Database connection failed. Please check MySQL and DBConnection.java.</p>");
                        } else {
                             String sql = "SELECT item_id, name, price, veg_nonveg, image_name "
                           + "FROM menu_items WHERE meal_type = ?";

                            ps = con.prepareStatement(sql);
                            ps.setString(1, meal);
                            rs = ps.executeQuery();

                            while (rs.next()) {
                                hasItems = true;

                                String itemName = rs.getString("name");
                                String vegType = rs.getString("veg_nonveg");
                                String imageName = rs.getString("image_name");
                                int price = rs.getInt("price");
                                int itemId = rs.getInt("item_id");

                                if (itemName == null) itemName = "";
                                if (vegType == null) vegType = "veg";
                                if (imageName == null || imageName.trim().isEmpty()) {
                                    imageName = "default-food.jpg";
                                }

                                String safeName = itemName
                                    .replace("&", "&amp;")
                                    .replace("<", "&lt;")
                                    .replace(">", "&gt;")
                                    .replace("\"", "&quot;")
                                    .replace("'", "&#39;");
                %>

                    
                                <div class="menu-item-card"
                                onclick="selectItem(this, '<%= safeName %>', <%= price %>, <%= itemId %>)">

                                <%
String homeImagePath;

if (imageName != null && imageName.startsWith("food_")) {
    homeImagePath = request.getContextPath() + "/food-images/" + imageName;
} else {
    homeImagePath = request.getContextPath() + "/images/" + imageName;
}
%>

<img
    src="<%= homeImagePath %>"
    alt="<%= safeName %>"
    class="menu-item-img"
    onerror="this.onerror=null; this.src='<%= request.getContextPath() %>/images/food-bg.jpg';"
/>

    <span class="dot <%= vegType %>"></span>

    <p class="item-name"><%= safeName %></p>

    <p class="item-price">&#8377;<%= price %></p>

</div>

                <%
                            }

                            if (!hasItems) {
                %>
                    <p class="no-items">No items added for <%= meal %> yet.</p>
                <%
                            }
                        }

                    } catch (SQLException e) {
                        application.log("Error loading menu for " + meal, e);
                        e.printStackTrace();
                %>
                    <p class="no-items">Unable to load the menu. Please try again.</p>
                <%
                    } finally {
                        try { if (rs != null) rs.close(); } catch (SQLException e) { }
                        try { if (ps != null) ps.close(); } catch (SQLException e) { }
                        try { if (con != null) con.close(); } catch (SQLException e) { }
                    }
                %>
            </div>

        <%
            }
        %>
    </section>


   <!-- SELECTED ITEM BAR -->
        <div class="selected-bar" id="selectedBar">
            <span id="selectedText"></span>
            <button class="proceed-btn" onclick="openSlotPopup()">Proceed to Book Slot &rarr;</button>
        </div>
    
    <!-- SLOT POPUP -->
        <div class="modal-overlay" id="slotModal">
            <div class="modal-box">
            <button class="modal-close" onclick="closeModal()">&times;</button>
            <div id="modalContent"></div>
            </div>
        </div>

    <!-- FOOTER -->
    <footer>
        <p>&copy; 2026 MessSystem &mdash; Built for students, by students.</p>
    </footer>

    <script src="home.js"></script>
</body>
</html>