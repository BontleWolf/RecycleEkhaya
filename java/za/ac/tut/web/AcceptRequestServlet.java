package za.ac.tut.web;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import za.ac.tut.db.DBManager;

public class AcceptRequestServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        // Get current logged in centre user
        HttpSession session = request.getSession(false);
        Integer centreId = null;
        
        if (session != null) {
            centreId = (Integer) session.getAttribute("userId");
        }
        
        if (centreId == null) {
            out.println("<script>");
            out.println("alert('Please login first');");
            out.println("window.location.href='login.html';");
            out.println("</script>");
            return;
        }
        
        // Get request parameters
        String requestIdStr = request.getParameter("requestId");
        String householdUserIdStr = request.getParameter("householdUserId");
        
        if (requestIdStr == null || householdUserIdStr == null) {
            out.println("<script>");
            out.println("alert('Missing request information');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
            return;
        }
        
        int requestId = Integer.parseInt(requestIdStr);
        int householdUserId = Integer.parseInt(householdUserIdStr);
        
        Connection conn = null;
        PreparedStatement ps = null;
        
        try {
            conn = DBManager.getConnection();
            conn.setAutoCommit(false);
            
            // 1. Update the PICKUP_REQUEST table - assign centre and change status
            String updateSql = "UPDATE PICKUP_REQUEST SET centre_id = ?, request_status = 'scheduled' WHERE request_id = ? AND centre_id = ? AND request_status = 'pending'";
            ps = conn.prepareStatement(updateSql);
            ps.setInt(1, centreId);
            ps.setInt(2, requestId);
            ps.setInt(3, centreId);
            
            int result = ps.executeUpdate();
            
            if (result == 0) {
                conn.rollback();
                out.println("<script>");
                out.println("alert('This request has already been accepted by another centre or is no longer available.');");
                out.println("window.location.href='centre_requests.jsp';");
                out.println("</script>");
                return;
            }
            ps.close();
            
            // 2. Get the estimated weight and materials for this request
            String weightSql = "SELECT SUM(estimated_weight) as total_weight FROM PICKUP_ITEM WHERE request_id = ?";
            ps = conn.prepareStatement(weightSql);
            ps.setInt(1, requestId);
            ResultSet rs = ps.executeQuery();
            double estimatedWeight = 0;
            if (rs.next()) {
                estimatedWeight = rs.getDouble("total_weight");
            }
            rs.close();
            ps.close();
            
            // 3. Insert into COLLECTION_RECORD table (for tracking)
            // Note: actual_weight and amount_owed will be updated later when collection happens
            String insertSql = "INSERT INTO COLLECTION_RECORD (request_id, centre_id, actual_weight, amount_owed, collection_date) VALUES (?, ?, 0, 0, CURDATE())";
            ps = conn.prepareStatement(insertSql);
            ps.setInt(1, requestId);
            ps.setInt(2, centreId);
            ps.executeUpdate();
            ps.close();
            
            conn.commit();

            try {
                EmailService.notifyHouseholdPickupAccepted(conn, requestId);
            } catch (Exception emailError) {
                System.err.println("Pickup request accepted, but household email notification failed: " + emailError.getMessage());
                emailError.printStackTrace();
            }
            
            // Success message
            out.println("<script>");
            out.println("alert('Pickup request #" + requestId + " accepted successfully!');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
            
        } catch (SQLException e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {}
            
            out.println("<script>");
            out.println("alert('Database error: " + e.getMessage().replace("'", "\\'") + "');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
            
        } catch (Exception e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (SQLException ex) {}
            
            out.println("<script>");
            out.println("alert('Error: " + e.getMessage().replace("'", "\\'") + "');");
            out.println("window.location.href='centre_requests.jsp';");
            out.println("</script>");
            
        } finally {
            try { if (ps != null) ps.close(); } catch (SQLException e) {}
            try { if (conn != null) conn.close(); } catch (SQLException e) {}
        }
    }
}
