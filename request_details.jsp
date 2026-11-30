<%-- 
    File: request_details.jsp
    Fixed version matching your database schema
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.*"%>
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
    
    if (!"recycle_centre".equalsIgnoreCase(userRole) && !"recycle_center".equalsIgnoreCase(userRole)) {
        response.sendRedirect("household_user_dashboard.jsp");
        return;
    }
    
    String requestIdParam = request.getParameter("requestId");
    String householdIdParam = request.getParameter("householdId");
    
    if (requestIdParam == null || householdIdParam == null) {
        response.sendRedirect("centre_requests.jsp");
        return;
    }
    
    int requestId = Integer.parseInt(requestIdParam);
    int householdId = Integer.parseInt(householdIdParam);
    
    // Data variables - matching your schema
    String scheduledDate = "";
    String createdDate = "";
    String status = "";
    String pickupStreet = "";
    String pickupCity = "";
    String pickupProvince = "";
    String userFirstName = "";
    String userLastName = "";
    String userPhone = "";
    String userEmail = "";
    String userStreet = "";
    String userCity = "";
    double totalWeight = 0.0;
    double currentWalletBalance = 0.0;
    double lastAmountPaid = 0.0;
    
    Connection conn = null;
    
    try {
        conn = DBManager.getConnection();
        
        // Get request details - using correct column names from your schema
        String sql = "SELECT request_id, scheduled_date, created_date, request_status, " +
                    "pickup_street_address, pickup_city, pickup_province " +
                    "FROM PICKUP_REQUEST WHERE request_id = ?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setInt(1, requestId);
        ResultSet rs = ps.executeQuery();
        
        if (rs.next()) {
            scheduledDate = rs.getString("scheduled_date");
            createdDate = rs.getString("created_date");
            status = rs.getString("request_status");
            pickupStreet = rs.getString("pickup_street_address");
            pickupCity = rs.getString("pickup_city");
            pickupProvince = rs.getString("pickup_province");
            
            // Get total weight from PICKUP_ITEM
            String weightSql = "SELECT SUM(estimated_weight) as total FROM PICKUP_ITEM WHERE request_id = ?";
            PreparedStatement ps2 = conn.prepareStatement(weightSql);
            ps2.setInt(1, requestId);
            ResultSet rs2 = ps2.executeQuery();
            if (rs2.next()) {
                totalWeight = rs2.getDouble("total");
            }
            rs2.close();
            ps2.close();
        }
        rs.close();
        ps.close();
        
        // Get household details from HOUSEHOLD_USER and USERS
        String userSql = "SELECT hu.first_name, hu.last_name, hu.phone_number, hu.street_address, hu.city, " +
                        "u.email_address FROM HOUSEHOLD_USER hu JOIN USERS u ON hu.user_id = u.user_id " +
                        "WHERE hu.user_id = ?";
        PreparedStatement ps3 = conn.prepareStatement(userSql);
        ps3.setInt(1, householdId);
        ResultSet rs3 = ps3.executeQuery();
        
        if (rs3.next()) {
            userFirstName = rs3.getString("first_name");
            userLastName = rs3.getString("last_name");
            userPhone = rs3.getString("phone_number");
            userEmail = rs3.getString("email_address");
            userStreet = rs3.getString("street_address");
            userCity = rs3.getString("city");
        }
        rs3.close();
        ps3.close();
        
        // Get current wallet balance from WALLET
        String walletSql = "SELECT balance FROM WALLET WHERE household_user_id = ?";
        PreparedStatement ps4 = conn.prepareStatement(walletSql);
        ps4.setInt(1, householdId);
        ResultSet rs4 = ps4.executeQuery();
        if (rs4.next()) {
            currentWalletBalance = rs4.getDouble("balance");
        }
        rs4.close();
        ps4.close();
        
        // Get last payment amount if completed
        if ("completed".equalsIgnoreCase(status)) {
            String paymentSql = "SELECT amount_owed FROM COLLECTION_RECORD WHERE request_id = ?";
            PreparedStatement ps5 = conn.prepareStatement(paymentSql);
            ps5.setInt(1, requestId);
            ResultSet rs5 = ps5.executeQuery();
            if (rs5.next()) {
                lastAmountPaid = rs5.getDouble("amount_owed");
            }
            rs5.close();
            ps5.close();
        }
        
        conn.close();
        
    } catch (Exception e) {
        e.printStackTrace();
        System.err.println("Error loading request details: " + e.getMessage());
    }
    
    boolean isCompleted = "completed".equalsIgnoreCase(status);
    boolean isScheduled = "scheduled".equalsIgnoreCase(status);
    boolean isPending = "pending".equalsIgnoreCase(status);
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Request Details - Recycle Ekhaya</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="styling/Household_user_dashboard.css">
    <style>
        body { background: #1a1d21; font-family: 'Inter', sans-serif; padding: 40px 20px; }
        .container { max-width: 900px; margin: 0 auto; }
        .back-link { color: #597226; text-decoration: none; margin-bottom: 20px; display: inline-block; }
        .card { background: white; border-radius: 16px; overflow: hidden; margin-bottom: 20px; box-shadow: 0 4px 20px rgba(0,0,0,0.1); }
        .card-header { background: linear-gradient(135deg, #597226, #6e8f2f); color: white; padding: 20px 24px; }
        .card-header h1 { font-size: 22px; margin: 0; }
        .detail-section { padding: 20px 24px; border-bottom: 1px solid #eee; }
        .detail-section h3 { color: #597226; font-size: 16px; margin-bottom: 15px; }
        .detail-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 15px; }
        .detail-label { font-size: 11px; color: #8a9680; text-transform: uppercase; }
        .detail-value { font-size: 14px; color: #333; margin-top: 4px; font-weight: 500; }
        .status-badge { padding: 6px 14px; border-radius: 20px; font-size: 13px; font-weight: 600; display: inline-block; }
        .status-pending { background: #fff3e0; color: #ff9800; }
        .status-scheduled { background: #e3f2fd; color: #2196f3; }
        .status-completed { background: #e8f5e9; color: #4caf50; }
        .btn { padding: 12px 24px; border: none; border-radius: 8px; cursor: pointer; font-weight: 600; text-decoration: none; display: inline-block; }
        .btn-back { background: #666; color: white; }
        .btn-accept { background: #4caf50; color: white; }
        .btn-decline { background: #f44336; color: white; }
        .action-buttons { padding: 20px 24px; background: #f9faf7; display: flex; gap: 15px; justify-content: flex-end; }
        .amount-section { background: #f0f7e8; padding: 15px; border-radius: 8px; margin-top: 15px; border-left: 4px solid #597226; }
        .amount-field { margin-bottom: 15px; }
        .amount-field label { font-size: 12px; font-weight: 600; color: #597226; display: block; margin-bottom: 5px; }
        .amount-field input, .amount-field textarea { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px; font-family: inherit; }
        .btn-confirm { background: #597226; color: white; width: 100%; }
        .wallet-box { background: #e8f5e9; padding: 15px; border-radius: 8px; margin-top: 10px; text-align: center; }
        .wallet-box .label { font-size: 12px; color: #2e7d32; }
        .wallet-box .amount { font-size: 24px; font-weight: 700; color: #2e7d32; }
        .payment-info { background: #e3f2fd; padding: 15px; border-radius: 8px; margin-top: 10px; }
        .payment-info .paid-amount { font-size: 20px; font-weight: 700; color: #1976d2; }
        .success-message { background: #e8f5e9; color: #2e7d32; padding: 12px; border-radius: 8px; margin-bottom: 15px; text-align: center; }
        .error-message { background: #ffebee; color: #c62828; padding: 12px; border-radius: 8px; margin-bottom: 15px; text-align: center; }
    </style>
</head>
<body>

<div class="container">
    <a href="centre_requests.jsp" class="back-link">← Back to Requests</a>
    
    <% if (request.getParameter("success") != null) { %>
        <div class="success-message">
            ✓ Pickup completed successfully! R<%= request.getParameter("amount") %> has been added to the household's wallet.
        </div>
    <% } %>
    
    <% if (request.getParameter("error") != null) { %>
        <div class="error-message">
            ✗ Error completing pickup. Please try again.
        </div>
    <% } %>
    
    <div class="card">
        <div class="card-header">
            <h1>Request Details - #<%= requestId %></h1>
        </div>
        
        <div style="padding: 15px 24px;">
            <span class="status-badge status-<%= status %>">Status: <%= status != null ? status.toUpperCase() : "UNKNOWN" %></span>
        </div>
        
        <div class="detail-section">
            <h3>Request Information</h3>
            <div class="detail-grid">
                <div><span class="detail-label">Request ID</span><div class="detail-value">#<%= requestId %></div></div>
                <div><span class="detail-label">Scheduled Date</span><div class="detail-value"><%= scheduledDate %></div></div>
                <div><span class="detail-label">Created Date</span><div class="detail-value"><%= createdDate %></div></div>
                <div><span class="detail-label">Pickup Address</span><div class="detail-value"><%= pickupStreet %>, <%= pickupCity %>, <%= pickupProvince %></div></div>
            </div>
        </div>
        
        <div class="detail-section">
            <h3>Household Information</h3>
            <div class="detail-grid">
                <div><span class="detail-label">User ID</span><div class="detail-value"><%= householdId %></div></div>
                <div><span class="detail-label">Full Name</span><div class="detail-value"><%= userFirstName %> <%= userLastName %></div></div>
                <div><span class="detail-label">Email</span><div class="detail-value"><%= userEmail %></div></div>
                <div><span class="detail-label">Phone</span><div class="detail-value"><%= userPhone %></div></div>
            </div>
            <div class="wallet-box">
                <div class="label">💰 Current Wallet Balance</div>
                <div class="amount">R <%= String.format("%.2f", currentWalletBalance) %></div>
            </div>
            <div style="margin-top: 10px; background: #f9faf7; padding: 10px; border-radius: 8px;">
                📍 Address: <%= userStreet %>, <%= userCity %>
            </div>
        </div>
        
        <div class="detail-section">
            <h3>Materials</h3>
            <div style="background: #f9faf7; padding: 15px; border-radius: 8px;">
                <div style="font-weight: 600; color: #597226;">Total Estimated Weight: <%= String.format("%.1f", totalWeight) %> kg</div>
                <div class="calculation-hint" style="font-size: 12px; color: #666; margin-top: 5px;">
                    💡 Suggested payment: R<%= String.format("%.2f", totalWeight * 10) %> (R10 per kg)
                </div>
            </div>
        </div>
        
        <% if (isCompleted) { %>
        <div class="detail-section" style="background: #e8f5e9;">
            <h3>✓ Payment Information</h3>
            <div class="payment-info">
                <div class="paid-amount">Amount Paid: R <%= String.format("%.2f", lastAmountPaid) %></div>
                <div style="margin-top: 10px;">This amount has been added to the household's wallet balance.</div>
            </div>
        </div>
        <% } %>
        
        <!-- Confirm Pickup Section -->
        <% if (!isCompleted && (isScheduled || isPending)) { %>
        <div class="detail-section" style="background: #f9faf7;">
            <h3>Complete Pickup - Enter Payment Amount</h3>
            <form action="ConfirmPickupServlet.do" method="POST" id="paymentForm">
                <input type="hidden" name="requestId" value="<%= requestId %>">
                <input type="hidden" name="householdUserId" value="<%= householdId %>">
                
                <div class="amount-section">
                    <div class="amount-field">
                        <label>💰 Enter Amount to Pay Household (R)</label>
                        <input type="number" id="amountToPay" name="amountToPay" 
                               step="0.01" min="0" required 
                               placeholder="Enter amount in Rands"
                               value="<%= String.format("%.2f", totalWeight * 10) %>">
                        <div class="calculation-hint" style="font-size: 11px; color: #666; margin-top: 5px;">
                            Suggested: R<%= String.format("%.2f", totalWeight * 10) %> based on <%= String.format("%.1f", totalWeight) %> kg
                        </div>
                    </div>
                    
                    <div class="amount-field">
                        <label>📦 Actual Weight Collected (kg)</label>
                        <input type="number" id="actualWeight" name="actualWeight" 
                               step="0.1" min="0" required 
                               placeholder="Enter actual weight"
                               value="<%= String.format("%.1f", totalWeight) %>">
                    </div>
                </div>
                
                <div style="margin-top: 15px;">
                    <button type="submit" class="btn btn-confirm" onclick="return confirmPayment()">
                        ✓ Confirm Pickup & Pay Household
                    </button>
                </div>
            </form>
        </div>
        <% } %>
        
        <div class="action-buttons">
            <a href="centre_requests.jsp" class="btn btn-back">Close</a>
            <% if (isPending) { %>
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

<script>
    const weightInput = document.getElementById('actualWeight');
    const amountInput = document.getElementById('amountToPay');
    const RATE = 10;
    
    function updateAmount() {
        if (weightInput && amountInput) {
            const weight = parseFloat(weightInput.value) || 0;
            const suggestedAmount = weight * RATE;
            amountInput.value = suggestedAmount.toFixed(2);
        }
    }
    
    if (weightInput) {
        weightInput.addEventListener('input', updateAmount);
    }
    
    function confirmPayment() {
        const amount = parseFloat(amountInput.value);
        const weight = parseFloat(weightInput.value);
        
        if (isNaN(amount) || amount <= 0) {
            alert('Please enter a valid amount to pay the household');
            return false;
        }
        
        if (isNaN(weight) || weight <= 0) {
            alert('Please enter the actual weight collected');
            return false;
        }
        
        return confirm(`Confirm payment of R${amount.toFixed(2)} to the household?\n\nThis amount will be added to their wallet balance.`);
    }
</script>

</body>
</html>