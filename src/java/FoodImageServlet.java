
import java.io.File;
import java.io.FileInputStream;
import java.io.OutputStream;
import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/food-images/*")
public class FoodImageServlet extends HttpServlet {

    protected void doGet(HttpServletRequest req,
                         HttpServletResponse resp)
                         throws ServletException, IOException {

        String fileName = req.getPathInfo();

        if (fileName == null || fileName.length() <= 1) {
            resp.sendError(404);
            return;
        }

        fileName = fileName.substring(1);

        // Allow only simple filenames
        if (fileName.contains("/") || fileName.contains("\\")
                || fileName.contains("..")) {
            resp.sendError(400);
            return;
        }

        File imageFile = new File(
            "C:/MessSystemUploads", fileName
        );

        if (!imageFile.exists() || !imageFile.isFile()) {
            resp.sendError(404);
            return;
        }

        String contentType = getServletContext()
                .getMimeType(fileName);

        if (contentType == null) {
            contentType = "application/octet-stream";
        }

        resp.setContentType(contentType);

        FileInputStream input = null;
        OutputStream output = null;

        try {
            input = new FileInputStream(imageFile);
            output = resp.getOutputStream();

            byte[] buffer = new byte[4096];
            int bytesRead;

            while ((bytesRead = input.read(buffer)) != -1) {
                output.write(buffer, 0, bytesRead);
            }

        } finally {
            if (input != null) {
                input.close();
            }
        }
    }
}
