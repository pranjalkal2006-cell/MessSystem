
import com.messsystem.util.DBConnection;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.io.IOException;

import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

@WebServlet("/AddMenuItemServlet")
@MultipartConfig(
    maxFileSize = 5242880,
    maxRequestSize = 6291456
)
public class AddMenuItemServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req,
                          HttpServletResponse resp)
                          throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String name = req.getParameter("name");
        int price = Integer.parseInt(req.getParameter("price"));
        String vegNonveg = req.getParameter("veg_nonveg");
        String mealType = req.getParameter("meal_type");

        Part imagePart = req.getPart("image_file");

        if (imagePart == null || imagePart.getSize() == 0) {
            resp.sendError(400, "Please select an image.");
            return;
        }

        // Get the original filename
        String header = imagePart.getHeader("content-disposition");
        String originalName = "";

        String[] parts = header.split(";");

        for (int i = 0; i < parts.length; i++) {
            String part = parts[i].trim();

            if (part.startsWith("filename=")) {
                originalName = part.substring(9).trim();
                originalName = originalName.replace("\"", "");
            }
        }

        // Remove any folder path from the filename
        originalName = originalName.replace("\\", "/");
        int lastSlash = originalName.lastIndexOf("/");
        originalName = originalName.substring(lastSlash + 1);

        // Accept only common image formats
        String extension = "";

        int dot = originalName.lastIndexOf(".");
        if (dot >= 0) {
            extension = originalName.substring(dot).toLowerCase();
        }

        if (!extension.matches("\\.(jpg|jpeg|png|gif|webp)")) {
            resp.sendError(400, "Only JPG, JPEG, PNG, GIF and WEBP images are allowed.");
            return;
        }

        // Generate a unique filename
        String imageName = "food_" + System.currentTimeMillis() + extension;

        // Find the project's images folder
        String uploadPath = "C:/MessSystemUploads";
        

        if (uploadPath == null) {
            resp.sendError(500, "Unable to locate images folder.");
            return;
        }

        File uploadFolder = new File(uploadPath);

        if (!uploadFolder.exists()) {
            uploadFolder.mkdirs();
        }

        File imageFile = new File(uploadFolder, imageName);

        getServletContext().log("IMAGE SAVED AT: " + imageFile.getAbsolutePath());

// Save the uploaded image
        InputStream input = null;
        OutputStream output = null;

        try {
            input = imagePart.getInputStream();
            output = new FileOutputStream(imageFile);

            byte[] buffer = new byte[1024];
            int bytesRead;

            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(500, "Image upload failed.");
            return;

        } finally {
            if (input != null) {
                try {
                    input.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }

            if (output != null) {
                try {
                    output.close();
                } catch (IOException e) {
                    e.printStackTrace();
                }
            }
        }

        // Save menu details and image filename in MySQL
        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            String sql = "INSERT INTO menu_items "
                       + "(name, price, veg_nonveg, meal_type, image_name) "
                       + "VALUES (?, ?, ?, ?, ?)";

            ps = con.prepareStatement(sql);

            ps.setString(1, name);
            ps.setInt(2, price);
            ps.setString(3, vegNonveg);
            ps.setString(4, mealType);
            ps.setString(5, imageName);

            ps.executeUpdate();

            resp.sendRedirect("addMenuItem.jsp?success=1");

        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(500, "Unable to save menu item. Check the server log.");

        } finally {
            if (ps != null) {
                try {
                    ps.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }

            if (con != null) {
                try {
                    con.close();
                } catch (Exception e) {
                    e.printStackTrace();
                }
            }
        }
    }
}
