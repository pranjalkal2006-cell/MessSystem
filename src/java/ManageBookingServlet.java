
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ManageBookingServlet")
public class ManageBookingServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        // Only Admin can update bookings
        if (session == null ||
            !"admin".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {

            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        Connection con = null;
        PreparedStatement ps = null;

        try {
            int bookingId = Integer.parseInt(
                    request.getParameter("booking_id"));

            String bookingStatus = request.getParameter("booking_status");

            // Validate booking status
            if (!"Placed".equals(bookingStatus) &&
                !"Ready".equals(bookingStatus) &&
                !"Picked Up".equals(bookingStatus) &&
                !"Cancelled".equals(bookingStatus)) {

                throw new Exception("Invalid booking status.");
            }

            con = com.messsystem.util.DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            String sql = "UPDATE mess_bookings SET booking_status=? "
                       + "WHERE booking_id=?";

            ps = con.prepareStatement(sql);
            ps.setString(1, bookingStatus);
            ps.setInt(2, bookingId);

            int result = ps.executeUpdate();

            if (result > 0) {
                response.sendRedirect(
                        request.getContextPath()
                        + "/manageBookings.jsp?success=1");
            } else {
                response.sendRedirect(
                        request.getContextPath()
                        + "/manageBookings.jsp?error=1");
            }

        } catch (Exception e) {
            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath()
                    + "/manageBookings.jsp?error=1");

        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
