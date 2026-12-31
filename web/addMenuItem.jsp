
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Menu Item</title>
    <link rel="stylesheet" type="text/css" href="style.css">
</head>
<body>

    <div class="form-container">
        <h2>Add Menu Item</h2>

        <form action="AddMenuItemServlet"
              method="post"
              enctype="multipart/form-data">

            <div class="form-group">
                <label>Name</label>
                <input type="text" name="name" required>
            </div>

            <div class="form-group">
                <label>Price</label>
                <input type="number" name="price" min="1" required>
            </div>

            <div class="form-group">
                <label>Type</label>
                <select name="veg_nonveg">
                    <option value="veg">Veg</option>
                    <option value="nonveg">Non-Veg</option>
                </select>
            </div>

            <div class="form-group">
                <label>Meal</label>
                <select name="meal_type">
                    <option value="breakfast">Breakfast</option>
                    <option value="lunch">Lunch</option>
                    <option value="dinner">Dinner</option>
                </select>
            </div>

            <div class="form-group">
                <label>Upload Food Image</label>
                <input type="file"
                       name="image_file"
                       accept="image/jpeg,image/png,image/gif,image/webp"
                       required>
            </div>

            <input type="submit" class="btn-submit" value="Add Item">

            <a href="home.jsp" class="back-home-btn">
                Back to Home
            </a>

        </form>
    </div>

</body>
</html>
