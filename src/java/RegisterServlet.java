
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.security.SecureRandom;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

    // Securely hash the password with a random salt
    private String hashPassword(String password) throws Exception {

        byte[] salt = new byte[16];
        SecureRandom random = new SecureRandom();
        random.nextBytes(salt);

        PBEKeySpec spec = new PBEKeySpec(
                password.toCharArray(), salt, 20000, 256);

        SecretKeyFactory factory =
                SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1");

        byte[] hash = factory.generateSecret(spec).getEncoded();
        spec.clearPassword();

        return toHex(salt) + ":" + toHex(hash);
    }

    private String toHex(byte[] bytes) {
        StringBuilder result = new StringBuilder();

        for (int i = 0; i < bytes.length; i++) {
            String hex = Integer.toHexString(bytes[i] & 0xff);

            if (hex.length() == 1) {
                result.append("0");
            }

            result.append(hex);
        }

        return result.toString();
    }

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (name == null || email == null || password == null) {
            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=1");
            return;
        }

        name = name.trim();
        email = email.trim();

        if (name.length() == 0 || name.length() > 50
                || email.length() == 0 || email.length() > 50
                || password.length() < 8) {

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=1");
            return;
        }

        Connection con = null;
        PreparedStatement check = null;
        PreparedStatement insert = null;
        ResultSet rs = null;

        try {
            con = com.messsystem.util.DBConnection.getConnection();

            if (con == null) {
                response.sendRedirect(
                        request.getContextPath() + "/register.jsp?error=1");
                return;
            }

            // Check whether email already exists
            String checkSql = "SELECT user_id FROM users WHERE email = ?";

            check = con.prepareStatement(checkSql);
            check.setString(1, email);

            rs = check.executeQuery();

            if (rs.next()) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/register.jsp?error=exists");
                return;
            }

            rs.close();
            rs = null;
            check.close();
            check = null;

            // Hash the password
            String hashedPassword = hashPassword(password);

            // Always register as student
            String sql = "INSERT INTO users "
                    + "(name, email, password, role) "
                    + "VALUES (?, ?, ?, 'student')";

            insert = con.prepareStatement(sql);

            insert.setString(1, name);
            insert.setString(2, email);
            insert.setString(3, hashedPassword);

            int result = insert.executeUpdate();

            if (result > 0) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/login.jsp?registered=1");
            } else {
                response.sendRedirect(
                        request.getContextPath() + "/register.jsp?error=1");
            }

        } catch (Exception e) {
            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + "/register.jsp?error=1");

        } finally {
            try {
                if (rs != null) rs.close();
                if (check != null) check.close();
                if (insert != null) insert.close();
                if (con != null) con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
