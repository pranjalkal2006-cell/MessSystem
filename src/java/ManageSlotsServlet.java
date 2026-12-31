
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ManageSlotsServlet")
public class ManageSlotsServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);

        if (session == null ||
            !"admin".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        Connection con = null;
        PreparedStatement ps = null;

        try {
            con = com.messsystem.util.DBConnection.getConnection();

            if (con == null) {
                throw new Exception("Database connection failed.");
            }

            if ("add".equals(action)) {

                String mealType = request.getParameter("meal_type");
                String startTime = request.getParameter("start_time");
                String endTime = request.getParameter("end_time");
                int capacity = Integer.parseInt(request.getParameter("capacity"));

                if (!isValidMeal(mealType) || capacity <= 0 ||
                    startTime == null || endTime == null ||
                    startTime.compareTo(endTime) >= 0) {
                    throw new Exception("Please enter valid slot details.");
                }

                String sql = "INSERT INTO mess_slots "
                        + "(meal_type, start_time, end_time, capacity) "
                        + "VALUES (?, ?, ?, ?)";

                ps = con.prepareStatement(sql);
                ps.setString(1, mealType);
                ps.setString(2, startTime);
                ps.setString(3, endTime);
                ps.setInt(4, capacity);

                ps.executeUpdate();

            } else if ("update".equals(action)) {

                int slotId = Integer.parseInt(request.getParameter("slot_id"));
                String mealType = request.getParameter("meal_type");
                String startTime = request.getParameter("start_time");
                String endTime = request.getParameter("end_time");
                int capacity = Integer.parseInt(request.getParameter("capacity"));

                if (!isValidMeal(mealType) || capacity <= 0 ||
                    startTime == null || endTime == null ||
                    startTime.compareTo(endTime) >= 0) {
                    throw new Exception("Please enter valid slot details.");
                }

                String sql = "UPDATE mess_slots SET meal_type=?, "
                        + "start_time=?, end_time=?, capacity=? "
                        + "WHERE slot_id=?";

                ps = con.prepareStatement(sql);
                ps.setString(1, mealType);
                ps.setString(2, startTime);
                ps.setString(3, endTime);
                ps.setInt(4, capacity);
                ps.setInt(5, slotId);

                ps.executeUpdate();

            } else if ("delete".equals(action)) {

                int slotId = Integer.parseInt(request.getParameter("slot_id"));

                String sql = "DELETE FROM mess_slots WHERE slot_id=?";

                ps = con.prepareStatement(sql);
                ps.setInt(1, slotId);

                ps.executeUpdate();

            } else {
                throw new Exception("Invalid action.");
            }

            response.sendRedirect(
                    request.getContextPath() + "/manageSlots.jsp?success=1");

        } catch (Exception e) {
            e.printStackTrace();

            response.sendRedirect(
                    request.getContextPath() + "/manageSlots.jsp?error=1");

        } finally {
            try {
                if (ps != null) ps.close();
                if (con != null) con.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }

    private boolean isValidMeal(String mealType) {
        return "breakfast".equals(mealType)
                || "lunch".equals(mealType)
                || "dinner".equals(mealType);
    }
}
