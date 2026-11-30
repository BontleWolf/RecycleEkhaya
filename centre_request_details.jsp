<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>

<%
    Integer requestId = (Integer) request.getAttribute("requestId");
    Integer householdId = (Integer) request.getAttribute("householdId");
    String scheduledDate = (String) request.getAttribute("scheduledDate");
    String createdDate = (String) request.getAttribute("createdDate");
    String status = (String) request.getAttribute("status");
    String pickupStreet = (String) request.getAttribute("pickupStreet");
    String pickupCity = (String) request.getAttribute("pickupCity");
    String pickupProvince = (String) request.getAttribute("pickupProvince");
    String pickupPostal = (String) request.getAttribute("pickupPostal");
    String notes = (String) request.getAttribute("notes");
    
    String userFirstName = (String) request.getAttribute("userFirstName");
    String userLastName = (String) request.getAttribute("userLastName");
    String userPhone = (String) request.getAttribute("userPhone");
    String userEmail = (String) request.getAttribute("userEmail");
    String userStreet = (String) request.getAttribute("userStreet");
    String userCity = (String) request.getAttribute("userCity");
    String userProvince = (String) request.getAttribute("userProvince");
    String userPostal = (String) request.getAttribute("userPostal");
    
    List<String[]> materialsList = (List<String[]>) request.getAttribute("materialsList");
    Double totalWeight = (Double) request.getAttribute("totalWeight");
    
    if (requestId == null) {
        response.sendRedirect("centre_requests.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Recycle Ekhaya — Request Details</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styling/Household_user_dashboard.css">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { background: #1a1d21; font-family: 'Inter', sans-serif; padding: 40px 20px; }
        .container { max-width: 900px; margin: 0 auto; }
        .back-link { color: #3b82f6; text-decoration: none; display: inline-block; margin-bottom: 20px; }
        .back-link:hover { text-decoration: underline; }
        .card { background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(0,0,0,0.1); margin-bottom: 20px; }
        .card-header { background: linear-gradient(135deg, #597226, #6e8f2f); color: white; padding: 20px 24px; }
        .card-header h1 { font-size: 22px; margin: 0; }
        .card-header p { margin: 5px 0 0; opacity: 0.9; font-size: 14px; }
        .detail-section { padding: 20px 24px; border-bottom: 1px solid #eee; }
        .detail-section:last-child { border-bottom: none; }
        .detail-section h3 { color: #597226; font-size: 16px; margin-bottom: 15px; padding-bottom: 5px; border-bottom: 2px solid #597226; display: inline-block; }
        .detail-grid { display: grid; grid-template-columns: repeat(2, 1fr); gap: 15px; }
        .detail-item { display: flex; flex-direction: column; }
        .detail-label { font-size: 11px; color: #8a9680; text-transform: uppercase; font-weight: 600; }
        .detail-value { font-size: 14px; color: #333; margin-top: 4px; font-weight: 500; }
        .address-box { background: #f9faf7; padding: 12px; border-radius: 8px; margin-top: 5px; }
        .materials-list { background: #f9faf7; border-radius: 8px; padding: 15px; }
        .material-item { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #e0e0e0; }
        .material-item:last-child { border-bottom: none; }
        .material-name { font-weight: 600; color: #597226; }
        .total-weight { border-top: 2px solid #597226; margin-top: 8px; padding-top: 10px; font-weight: 700; color: #597226; }
        .status-badge { display: inline-block; padding: 6px 14px; border-radius: 20px; font-size: 13px; font-weight: 600; }
        .status-pending { background: #fff3e0; color: #ff9800; }
        .status-scheduled { background: #e3f2fd; color: #2196f3; }
        .status-completed { background: #e8f5e9; color: #4caf50; }
        .status-cancelled { background: #ffebee; color: #f44336; }
        .action-buttons { display: flex; gap: 15px; justify-content: flex-end; padding: 20px 24px; background: #f9faf7; }
        .btn { padding: 12px 24px; border: none; border-radius: 8px; cursor: pointer; font-size: 14px; font-weight: 600; text-decoration: none; display: inline-block; }
        .btn-accept { background: #4caf50; color: white; }
        .btn-decline { background: #f44336; color: white; }
        .btn-back { background: #666; color: white; }
        .btn:hover { opacity: 0.85; }
    </style>
</head>
<body>

<div class="container">
    <a href="centre_requests.jsp" class="back-link">← Back to Requests</a>
    
    <div class="card">
        <div class="card-header">
            <h1>Request Details - #<%= requestId %></h1>
            <p>Complete information for this pickup request</p>
        </div>
        
        <div style="padding: 15px 24px; background: #f9faf7; border-bottom: 1px solid #eee;">
            <span class="status-badge status-<%= status %>">Status: <%= status != null ? status.toUpperCase() : "UNKNOWN" %></span>
        </div>
        
        <div class="detail-section">
            <h3>Request Information</h3>
            <div class="detail-grid">
                <div class="detail-item"><span class="detail-label">Request ID</span><span class="detail-value">#<%= requestId %></span></div>
                <div class="detail-item"><span class="detail-label">Scheduled Date</span><span class="detail-value"><%= scheduledDate %></span></div>
                <div class="detail-item"><span class="detail-label">Created Date</span><span class="detail-value"><%= createdDate %></span></div>
                <div class="detail-item"><span class="detail-label">Pickup Address</span><span class="detail-value"><%= pickupStreet %>, <%= pickupCity %>, <%= pickupProvince %>, <%= pickupPostal %></span></div>
            </div>
        </div>
        
        <div class="detail-section">
            <h3>Household User</h3>
            <div class="detail-grid">
                <div class="detail-item"><span class="detail-label">User ID</span><span class="detail-value"><%= householdId %></span></div>
                <div class="detail-item"><span class="detail-label">Full Name</span><span class="detail-value"><%= userFirstName %> <%= userLastName %></span></div>
                <div class="detail-item"><span class="detail-label">Email Address</span><span class="detail-value"><%= userEmail %></span></div>
                <div class="detail-item"><span class="detail-label">Phone Number</span><span class="detail-value"><%= userPhone %></span></div>
            </div>
        </div>
        
        <div class="detail-section">
            <h3>Registered Address</h3>
            <div class="address-box"><%= userStreet %><br><%= userCity %>, <%= userProvince %><br><%= userPostal %></div>
        </div>
        
        <div class="detail-section">
            <h3>Materials to Collect</h3>
            <div class="materials-list">
                <% if (materialsList != null && materialsList.size() > 0) { 
                    for (String[] material : materialsList) { 
                %>
                    <div class="material-item"><span class="material-name"><%= material[0] %></span><span><%= material[1] %> kg</span></div>
                <% } %>
                    <div class="material-item total-weight"><span>Total Estimated Weight</span><span><%= String.format("%.1f", totalWeight) %> kg</span></div>
                <% } else { %>
                    <div class="material-item">No materials found for this request</div>
                <% } %>
            </div>
        </div>
        
        <% if (notes != null && !notes.trim().isEmpty()) { %>
        <div class="detail-section">
            <h3>Additional Notes</h3>
            <div style="background: #f9faf7; padding: 12px; border-radius: 8px;"><%= notes %></div>
        </div>
        <% } %>
        
        <div class="action-buttons">
            <a href="centre_requests.jsp" class="btn btn-back">Close</a>
            <% if (status != null && "pending".equalsIgnoreCase(status)) { %>
                <form action="AcceptRequestServlet.do" method="POST" style="display: inline;">
                    <input type="hidden" name="requestId" value="<%= requestId %>">
                    <input type="hidden" name="householdUserId" value="<%= householdId %>">
                    <button type="submit" class="btn btn-accept">Accept Request</button>
                </form>
                <form action="DeclineRequestServlet.do" method="POST" style="display: inline;">
                    <input type="hidden" name="requestId" value="<%= requestId %>">
                    <button type="submit" class="btn btn-decline">Decline</button>
                </form>
            <% } %>
        </div>
    </div>
</div>

</body>
</html>