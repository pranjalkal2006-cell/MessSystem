
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.security.MessageDigest;
import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    private boolean verifyPassword(String password, String stored)
            throws Exception {

        String[] parts = stored.split(":");

        if (parts.length != 2) {
            // Temporary support for the original Admin account
            return password.equals(stored);
        }

        byte[] salt = fromHex(parts[0]);
        byte[] expectedHash = fromHex(parts[1]);

        PBEKeySpec spec = new PBEKeySpec(
                password.toCharArray(), salt, 20000, 256);

        SecretKeyFactory factory =
                SecretKeyFactory.getInstance("PBKDF2WithHmacSHA1");

        byte[] actualHash = factory.generateSecret(spec).getEncoded();
        spec.clearPassword();

        return MessageDigest.isEqual(expectedHash, actualHash);
    }

    private byte[] fromHex(String value) {
        int length = value.length();
        byte[] data = new byte[length / 2];

        for (int i = 0; i < length; i += 2) {
            data[i / 2] = (byte) Integer.parseInt(
                    value.substring(i, i + 2), 16);
        }

        return data;
    }

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        if (email == null || password == null || role == null) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        email = email.trim();
        role = role.trim().toLowerCase();

        if (!role.equals("admin") && !role.equals("student")) {
            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            con = com.messsystem.util.DBConnection.getConnection();

            if (con == null) {
                response.getWriter().println(
                        "Database connection failed.");
                return;
            }

            String sql = "SELECT user_id, name, email, password, role "
                    + "FROM users WHERE email = ? AND role = ?";

            ps = con.prepareStatement(sql);
            ps.setString(1, email);
            ps.setString(2, role);

            rs = ps.executeQuery();

            if (rs.next()) {

                String storedPassword = rs.getString("password");

                if (verifyPassword(password, storedPassword)) {

                    HttpSession oldSession = request.getSession(false);

                    if (oldSession != null) {
                        oldSession.invalidate();
                    }

                    HttpSession session = request.getSession(true);

                    session.setAttribute("userId", rs.getInt("user_id"));
                    session.setAttribute("userName", rs.getString("name"));
                    session.setAttribute("userEmail", rs.getString("email"));
                    session.setAttribute("role", rs.getString("role"));

                    if ("admin".equalsIgnoreCase(role)) {
                        response.sendRedirect(
                                request.getContextPath() + "/admin.jsp");
                    } else {
                        response.sendRedirect(
                                request.getContextPath() + "/home.jsp");
                    }

                } else {
                    response.sendRedirect(
                            request.getContextPath()
                            + "/login.jsp?error=1");
                }

            } else {
                response.sendRedirect(
                        request.getContextPath() + "/login.jsp?error=1");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().println("Login error: " + e.getMessage());

        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
