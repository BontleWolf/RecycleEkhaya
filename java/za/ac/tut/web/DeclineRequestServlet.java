package za.ac.tut.web;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import za.ac.tut.db.DBManager;

public class DeclineRequestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        int requestId = Integer.parseInt(request.getParameter("requestId"));
        
        Connection conn = null;
        
        try {
            conn = DBManager.getConnection();
            
            String updateSql = "UPDATE PICKUP_REQUEST SET request_status = 'cancelled' WHERE request_id = ?";
            PreparedStatement ps = conn.prepareStatement(updateSql);
            ps.setInt(1, requestId);
            ps.executeUpdate();
            ps.close();
            
            out.println("<script>");
            out.println("alert('Pickup request declined successfully!');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
            
        } catch (Exception e) {
            e.printStackTrace();
            out.println("<script>");
            out.println("alert('Error: " + e.getMessage().replace("'", "\\'") + "');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
        } finally {
            try { if (conn != null) conn.close(); } catch (SQLException e) {}
        }
    }
}