<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="za.ac.tut.db.DBManager"%>

<%
    // SESSION CHECK
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");
    
    if (userId == null || userName == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    // Check for recycle centre role (handle both spellings)
    if (!"recycle_centre".equalsIgnoreCase(userRole) && !"recycle_center".equalsIgnoreCase(userRole)) {
        response.sendRedirect("household_user_dashboard.jsp");
        return;
    }
    
    String firstName = userName;
    if (userName != null && userName.contains(" ")) {
        firstName = userName.substring(0, userName.indexOf(" "));
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recycle Ekhaya — Centre Requests</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styling/Household_user_dashboard.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { background: #1a1d21; font-family: 'Inter', sans-serif; }
        .container { max-width: 1400px; margin: 0 auto; padding: 20px; }
        .header { margin-bottom: 30px; }
        .header h1 { color: #fff; font-size: 28px; margin-bottom: 10px; }
        .header p { color: #8a9680; }
        .back-link { color: #597226; text-decoration: none; display: inline-block; margin-bottom: 20px; font-weight: 500; }
        .back-link:hover { text-decoration: underline; }
        .card { background: #fff; border-radius: 12px; overflow: hidden; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .card-header { padding: 20px 24px; border-bottom: 1px solid #eee; background: #f9faf7; }
        .card-header h2 { font-size: 18px; color: #1a1f0f; }
        .request-table { width: 100%; border-collapse: collapse; }
        .request-table th { text-align: left; padding: 15px 20px; background: #f9faf7; color: #8a9680; font-size: 11px; font-weight: 600; text-transform: uppercase; border-bottom: 1px solid #eee; }
        .request-table td { padding: 15px 20px; border-bottom: 1px solid #eee; color: #333; font-size: 14px; }
        .request-table tr:hover { background: #f9faf7; }
        .status-badge { display: inline-block; padding: 4px 10px; border-radius: 20px; font-size: 12px; font-weight: 500; }
        .status-pending { background: #fff3e0; color: #ff9800; }
        .status-scheduled { background: #e3f2fd; color: #2196f3; }
        .status-completed { background: #e8f5e9; color: #4caf50; }
        .status-cancelled { background: #ffebee; color: #f44336; }
        .btn { padding: 6px 14px; border: none; border-radius: 6px; cursor: pointer; font-size: 12px; font-weight: 500; margin: 2px; text-decoration: none; display: inline-block; }
        .btn-view { background: #2196f3; color: white; }
        .btn-accept { background: #4caf50; color: white; }
        .btn-decline { background: #f44336; color: white; }
        .btn:hover { opacity: 0.85; transform: translateY(-1px); }
        .empty-row td { text-align: center; padding: 40px; color: #999; }
        .filter-section { margin-bottom: 20px; display: flex; gap: 10px; justify-content: flex-end; }
        .filter-btn { padding: 8px 16px; border: 1px solid #597226; background: transparent; color: #597226; border-radius: 6px; cursor: pointer; font-size: 13px; transition: all 0.2s; }
        .filter-btn.active { background: #597226; color: white; }
        .filter-btn:hover { background: #597226; color: white; }
        .action-cell { white-space: nowrap; }
    </style>
</head>
<body>

<div class="container">
    <a href="recycle_center_dashboard.jsp" class="back-link">← Back to Dashboard</a>
    
    <div class="header">
        <h1>Pickup Requests</h1>
        <p>View and manage all household pickup requests</p>
    </div>
    
    <div class="filter-section">
        <button class="filter-btn active" data-filter="all">All</button>
        <button class="filter-btn" data-filter="pending">Pending</button>
        <button class="filter-btn" data-filter="scheduled">Scheduled</button>
        <button class="filter-btn" data-filter="completed">Completed</button>
        <button class="filter-btn" data-filter="cancelled">Cancelled</button>
    </div>
    
    <div class="card">
        <div class="card-header">
            <h2>All Pickup Requests</h2>
        </div>
        <table class="request-table" id="requestsTable">
            <thead>
                <tr>
                    <th>Request ID</th>
                    <th>Household Name</th>
                    <th>City</th>
                    <th>Province</th>
                    <th>Scheduled Date</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <%
                    Connection conn = null;
                    PreparedStatement ps = null;
                    ResultSet rs = null;
                    try {
                        conn = DBManager.getConnection();
                        String sql = "SELECT pr.request_id, pr.household_user_id, pr.pickup_city, pr.pickup_province, " +
                                   "pr.scheduled_date, pr.request_status, hu.first_name, hu.last_name " +
                                   "FROM PICKUP_REQUEST pr " +
                                   "JOIN HOUSEHOLD_USER hu ON pr.household_user_id = hu.user_id " +
                                   "WHERE pr.centre_id = ? " +
                                   "ORDER BY pr.request_id DESC";
                        ps = conn.prepareStatement(sql);
                        ps.setInt(1, userId);
                        rs = ps.executeQuery();
                        
                        boolean hasData = false;
                        while (rs.next()) {
                            hasData = true;
                            int reqId = rs.getInt("request_id");
                            int houseId = rs.getInt("household_user_id");
                            String householdName = rs.getString("first_name") + " " + rs.getString("last_name");
                            String city = rs.getString("pickup_city");
                            String province = rs.getString("pickup_province");
                            String date = rs.getString("scheduled_date");
                            String status = rs.getString("request_status");
                            // Convert status to lowercase for consistent filtering
                            String statusLower = status != null ? status.toLowerCase() : "unknown";
                %>
                <tr data-status="<%= statusLower %>">
                    <td><a href="request_details.jsp?requestId=<%= reqId %>&householdId=<%= houseId %>" style="color: #333; text-decoration: none; font-weight: 500;">#<%= reqId %></a></a></td>
                    <td><%= householdName %> <span style="color:#888; font-size:11px;">(ID: <%= houseId %>)</span></a></td>
                    <td><%= city != null ? city : "N/A" %></a></td>
                    <td><%= province != null ? province : "N/A" %></a></td>
                    <td><%= date != null ? date : "N/A" %></a></td>
                    <td><span class="status-badge status-<%= statusLower %>"><%= status != null ? status : "unknown" %></span></a></td>
                    <td class="action-cell">
                        <a href="request_details.jsp?requestId=<%= reqId %>&householdId=<%= houseId %>" class="btn btn-view">View Details</a>
                        
                        <% if (status != null && "pending".equalsIgnoreCase(status)) { %>
                            <form action="AcceptRequestServlet.do" method="POST" style="display: inline;">
                                <input type="hidden" name="requestId" value="<%= reqId %>">
                                <input type="hidden" name="householdUserId" value="<%= houseId %>">
                                <button type="submit" class="btn btn-accept" onclick="return confirm('Accept this pickup request?')">Accept</button>
                            </form>
                            <form action="DeclineRequestServlet.do" method="POST" style="display: inline;">
                                <input type="hidden" name="requestId" value="<%= reqId %>">
                                <button type="submit" class="btn btn-decline" onclick="return confirm('Decline this pickup request?')">Decline</button>
                            </form>
                        <% } else if (status != null && "scheduled".equalsIgnoreCase(status)) { %>
                            <span style="color:#4caf50; font-weight:500;">✓ Accepted</span>
                        <% } else if (status != null && "completed".equalsIgnoreCase(status)) { %>
                            <span style="color:#597226; font-weight:500;">✓ Completed</span>
                        <% } else if (status != null && "cancelled".equalsIgnoreCase(status)) { %>
                            <span style="color:#f44336; font-weight:500;">✗ Declined</span>
                        <% } %>
                    </a></td>
                </tr>
                <%
                        }
                        if (!hasData) {
                %>
                    <tr class="empty-row"><td colspan="7">No pickup requests found.</a></a></a></td>
                <%
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                %>
                    <tr class="empty-row"><td colspan="7">Error loading requests: <%= e.getMessage() %></a></a></a></td>
                <%
                    } finally {
                        try { if (rs != null) rs.close(); } catch (SQLException e) {}
                        try { if (ps != null) ps.close(); } catch (SQLException e) {}
                        try { if (conn != null) conn.close(); } catch (SQLException e) {}
                    }
                %>
            </tbody>
        </table>
    </div>
</div>

<script>
    // Filter functionality - FIXED
    document.addEventListener('DOMContentLoaded', function() {
        const filterBtns = document.querySelectorAll('.filter-btn');
        const tableRows = document.querySelectorAll('#requestsTable tbody tr');
        
        console.log('Filter buttons found:', filterBtns.length);
        console.log('Table rows found:', tableRows.length);
        
        // Log each row's status for debugging
        tableRows.forEach((row, index) => {
            if (!row.classList.contains('empty-row')) {
                const status = row.getAttribute('data-status');
                console.log(`Row ${index} status:`, status);
            }
        });
        
        filterBtns.forEach(btn => {
            btn.addEventListener('click', function() {
                // Update active button
                filterBtns.forEach(b => b.classList.remove('active'));
                this.classList.add('active');
                
                const filterValue = this.getAttribute('data-filter');
                console.log('Filter clicked:', filterValue);
                
                let visibleCount = 0;
                
                tableRows.forEach(row => {
                    // Skip empty row message
                    if (row.classList.contains('empty-row')) {
                        return;
                    }
                    
                    const status = row.getAttribute('data-status');
                    
                    if (filterValue === 'all') {
                        row.style.display = '';
                        visibleCount++;
                    } else if (status === filterValue) {
                        row.style.display = '';
                        visibleCount++;
                    } else {
                        row.style.display = 'none';
                    }
                });
                
                console.log('Visible rows after filter:', visibleCount);
            });
        });
    });
</script>

</body>
</html>
