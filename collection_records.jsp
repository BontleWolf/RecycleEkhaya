<%-- 
    File: edit_collection_record.jsp
    Page for editing collection records
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="za.ac.tut.db.DBManager"%>

<%
    // SESSION CHECK - Redirect to login if not authenticated
    Integer userId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userEmail = (String) session.getAttribute("userEmail");
    String userRole = (String) session.getAttribute("userRole");
    
    if (userId == null || userName == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    // Check if user is recycle centre or admin
    if (!"recycle_centre".equalsIgnoreCase(userRole) && !"recycle_center".equalsIgnoreCase(userRole) && !"admin".equalsIgnoreCase(userRole)) {
        response.sendRedirect("household_user_dashboard.jsp");
        return;
    }
    
    String requestIdParam = request.getParameter("id");
    int recordId = 0;
    int requestId = 0;
    int householdUserId = 0;
    double actualWeight = 0.0;
    double pointsEarned = 0.0;
    String pickupDate = "";
    String requestStatus = "";
    String householdName = "";
    String errorMessage = null;
    
    if (requestIdParam != null && !requestIdParam.isEmpty()) {
        try {
            recordId = Integer.parseInt(requestIdParam);
            
            Connection conn = null;
            PreparedStatement ps = null;
            ResultSet rs = null;
            
            try {
                conn = DBManager.getConnection();
                String sql = "SELECT cr.record_id, cr.request_id, cr.household_user_id, cr.actual_weight, " +
                           "cr.points_earned, cr.pickup_date, pr.request_status, " +
                           "hu.first_name, hu.last_name " +
                           "FROM COLLECTION_RECORD cr " +
                           "JOIN PICKUP_REQUEST pr ON cr.request_id = pr.request_id " +
                           "JOIN HOUSEHOLD_USER hu ON cr.household_user_id = hu.user_id " +
                           "WHERE cr.record_id = ?";
                ps = conn.prepareStatement(sql);
                ps.setInt(1, recordId);
                rs = ps.executeQuery();
                
                if (rs.next()) {
                    requestId = rs.getInt("request_id");
                    householdUserId = rs.getInt("household_user_id");
                    actualWeight = rs.getDouble("actual_weight");
                    pointsEarned = rs.getDouble("points_earned");
                    pickupDate = rs.getString("pickup_date");
                    requestStatus = rs.getString("request_status");
                    householdName = rs.getString("first_name") + " " + rs.getString("last_name");
                } else {
                    errorMessage = "Record not found";
                }
                
            } catch (Exception e) {
                errorMessage = "Error loading record: " + e.getMessage();
                e.printStackTrace();
            } finally {
                try { if (rs != null) rs.close(); } catch (SQLException e) {}
                try { if (ps != null) ps.close(); } catch (SQLException e) {}
                try { if (conn != null) conn.close(); } catch (SQLException e) {}
            }
        } catch (NumberFormatException e) {
            errorMessage = "Invalid record ID";
        }
    } else {
        errorMessage = "No record ID provided";
    }
    
    String firstName = userName;
    if (userName != null && userName.contains(" ")) {
        firstName = userName.substring(0, userName.indexOf(" "));
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Recycle Ekhaya — Edit Collection Record</title>

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet" />

    <!-- Local CSS file -->
    <link rel="stylesheet" href="styling/Household_user_dashboard.css" />

    <style>
        body {
            background: #1a1a2e;
            font-family: 'Inter', sans-serif;
            min-height: 100vh;
        }

        .main.no-sidebar {
            margin-left: 0;
        }

        .content {
            padding: 28px 28px 40px;
            max-width: 1280px;
            width: 100%;
            margin: 0 auto;
        }

        .edit-container {
            width: 100%;
            max-width: 920px;
            margin: 0 auto;
        }

        .page-brand {
            display: flex;
            align-items: center;
            gap: 14px;
            margin-bottom: 18px;
        }

        .brand-title {
            font-size: 18px;
            font-weight: 700;
            color: #ffffff;
            margin: 0;
        }

        .brand-subtitle {
            font-size: 13px;
            color: #cbd5e1;
            margin: 0;
        }

        .edit-header {
            text-align: left;
            margin-bottom: 24px;
        }

        .edit-header h1 {
            font-size: 28px;
            font-weight: 700;
            color: #ffffff;
            margin-bottom: 8px;
        }

        .edit-header p {
            font-size: 14px;
            color: #cbd5e1;
        }

        .back-link {
            display: inline-block;
            margin-bottom: 24px;
            color: #597226;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
        }

        .back-link:hover {
            text-decoration: underline;
        }

        .form-card {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
            border: 1px solid #eef2f6;
            overflow: hidden;
            margin-bottom: 20px;
        }

        .form-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 20px 24px 16px;
            border-bottom: 1px solid #eef2f6;
        }

        .form-card-title {
            font-size: 15px;
            font-weight: 600;
            color: #1a1a2e;
        }

        .form-card-body {
            padding: 24px;
        }

        .form-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
        }

        .form-group.full {
            grid-column: 1 / -1;
        }

        .form-group {
            display: flex;
            flex-direction: column;
            gap: 8px;
        }

        .form-label {
            font-size: 13px;
            font-weight: 600;
            color: #1a1a2e;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-input,
        .form-select {
            padding: 12px 14px;
            border: 1px solid #eef2f6;
            border-radius: 8px;
            font-family: 'Inter', sans-serif;
            font-size: 14px;
            color: #1a1a2e;
            background: #ffffff;
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        .form-input:focus,
        .form-select:focus {
            outline: none;
            border-color: #597226;
            box-shadow: 0 0 0 3px rgba(89, 114, 38, 0.1);
        }

        .form-input:disabled,
        .form-select:disabled {
            background: #f9faf7;
            color: #666;
            cursor: not-allowed;
        }

        .input-group {
            display: flex;
            gap: 8px;
        }

        .input-group .form-input {
            flex: 1;
        }

        .btn-secondary {
            padding: 12px 14px;
            border: 1px solid #eef2f6;
            border-radius: 8px;
            background: #f3f4f6;
            color: #1a1a2e;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: background 0.2s, border-color 0.2s;
        }

        .btn-secondary:hover {
            background: #e5e7eb;
            border-color: #d1d5db;
        }

        .form-actions {
            display: flex;
            gap: 12px;
            padding: 24px;
            border-top: 1px solid #eef2f6;
            background: #f9faf7;
            justify-content: flex-end;
        }

        .btn-save,
        .btn-cancel {
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.2s ease;
        }

        .btn-save {
            background: #597226;
            color: #ffffff;
        }

        .btn-save:hover {
            background: #3d5119;
            box-shadow: 0 4px 12px rgba(89, 114, 38, 0.2);
        }

        .btn-cancel {
            background: transparent;
            color: #666;
            border: 1px solid #eef2f6;
        }

        .btn-cancel:hover {
            background: #f9faf7;
            border-color: #999;
        }

        .form-hint {
            font-size: 12px;
            color: #666;
            margin-top: 4px;
        }

        .error-alert {
            background: #fee2e2;
            border-left: 4px solid #f44336;
            padding: 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            color: #d32f2f;
        }

        @media (max-width: 640px) {
            .form-grid {
                grid-template-columns: 1fr;
            }

            .form-actions {
                flex-direction: column;
            }

            .btn-save,
            .btn-cancel {
                width: 100%;
            }
        }
    </style>
</head>

<body>
    <div class="main no-sidebar">
        <main class="content">
            <div class="edit-container">
                <a href="centre_requests.jsp" class="back-link">← Back to Requests</a>

                <div class="page-brand">
                    <div class="logo-icon">♻️</div>
                    <div>
                        <h2 class="brand-title">Recycle Ekhaya</h2>
                        <p class="brand-subtitle">Edit collection record</p>
                    </div>
                </div>

                <div class="edit-header">
                    <h1>Edit Collection Record</h1>
                    <p>Update the request and collection details for this record.</p>
                </div>

                <% if (errorMessage != null) { %>
                    <div class="error-alert">
                        <strong>Error:</strong> <%= errorMessage %>
                    </div>
                <% } else { %>

                <form id="editRecordForm" action="UpdateCollectionRecordServlet.do" method="POST">
                    <div class="form-card">
                        <div class="form-card-header">
                            <span class="form-card-title">Record Information</span>
                        </div>
                        <div class="form-card-body">
                            <div class="form-grid">
                                <div class="form-group">
                                    <label class="form-label" for="recordId">Record ID</label>
                                    <input id="recordId" name="recordId" class="form-input" type="text" value="<%= recordId %>" readonly />
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="requestId">Request ID</label>
                                    <input id="requestId" name="requestId" class="form-input" type="text" value="<%= requestId %>" readonly />
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="householdName">Household User</label>
                                    <div class="input-group">
                                        <input id="householdName" class="form-input" type="text" value="<%= householdName %>" readonly />
                                        <input type="hidden" id="householdUserId" name="householdUserId" value="<%= householdUserId %>" />
                                        <button type="button" id="viewUserBtn" class="btn-secondary">View</button>
                                    </div>
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="requestStatus">Request Status</label>
                                    <input id="requestStatus" class="form-input" type="text" value="<%= requestStatus %>" readonly />
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="actualWeight">Actual Weight (kg)</label>
                                    <input id="actualWeight" name="actualWeight" class="form-input" type="number" step="0.1" min="0" value="<%= actualWeight %>" required />
                                </div>
                                <div class="form-group">
                                    <label class="form-label" for="pointsEarned">Points Earned (R)</label>
                                    <input id="pointsEarned" name="pointsEarned" class="form-input" type="text" readonly />
                                </div>
                                <div class="form-group full">
                                    <label class="form-label" for="pickupDate">Collection Date</label>
                                    <input id="pickupDate" name="pickupDate" class="form-input" type="date" value="<%= pickupDate %>" required />
                                </div>
                            </div>
                        </div>
                        <div class="form-actions">
                            <button type="button" class="btn-cancel" id="cancelBtn">Cancel</button>
                            <button type="submit" class="btn-save" id="saveBtn">Save Record</button>
                        </div>
                    </div>
                </form>
                <% } %>
            </div>
        </main>
    </div>

    <script>
        // Calculate points earned: R10 per kg
        const RATE_PER_KG = 10;

        function calculatePoints(weight) {
            return weight * RATE_PER_KG;
        }

        function updatePointsDisplay() {
            const weightInput = document.getElementById('actualWeight');
            const pointsInput = document.getElementById('pointsEarned');
            
            if (weightInput && pointsInput) {
                const weight = parseFloat(weightInput.value) || 0;
                const points = calculatePoints(weight);
                pointsInput.value = 'R ' + points.toFixed(2);
            }
        }

        // View user details
        function viewUser() {
            const userId = document.getElementById('householdUserId').value;
            if (userId) {
                window.location.href = 'view_household.jsp?id=' + userId;
            } else {
                alert('User ID not found');
            }
        }

        // Show toast notification
        function showToast(message, isError = false) {
            const toast = document.createElement('div');
            toast.textContent = message;
            toast.style.position = 'fixed';
            toast.style.right = '24px';
            toast.style.bottom = '24px';
            toast.style.background = isError ? '#f44336' : '#597226';
            toast.style.color = '#fff';
            toast.style.padding = '12px 18px';
            toast.style.borderRadius = '8px';
            toast.style.boxShadow = '0 12px 30px rgba(0, 0, 0, 0.25)';
            toast.style.fontSize = '14px';
            toast.style.fontWeight = '500';
            toast.style.zIndex = '9999';
            toast.style.opacity = '0';
            toast.style.transition = 'opacity 0.2s ease, transform 0.2s ease';
            toast.style.transform = 'translateY(10px)';
            document.body.appendChild(toast);

            requestAnimationFrame(() => {
                toast.style.opacity = '1';
                toast.style.transform = 'translateY(0)';
            });

            setTimeout(() => {
                toast.style.opacity = '0';
                toast.style.transform = 'translateY(10px)';
                setTimeout(() => {
                    toast.remove();
                }, 200);
            }, 3000);
        }

        // Handle form submission via AJAX
        function handleFormSubmit(event) {
            event.preventDefault();
            
            const form = document.getElementById('editRecordForm');
            const formData = new FormData(form);
            
            // Show loading state
            const saveBtn = document.getElementById('saveBtn');
            const originalText = saveBtn.textContent;
            saveBtn.textContent = 'Saving...';
            saveBtn.disabled = true;
            
            fetch('UpdateCollectionRecordServlet.do', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    showToast('Record saved successfully!');
                    setTimeout(() => {
                        window.location.href = 'centre_requests.jsp';
                    }, 2000);
                } else {
                    showToast('Error: ' + data.message, true);
                    saveBtn.textContent = originalText;
                    saveBtn.disabled = false;
                }
            })
            .catch(error => {
                console.error('Error:', error);
                showToast('Error saving record. Please try again.', true);
                saveBtn.textContent = originalText;
                saveBtn.disabled = false;
            });
        }

        // Event listeners
        document.addEventListener('DOMContentLoaded', function() {
            updatePointsDisplay();
            
            const weightInput = document.getElementById('actualWeight');
            if (weightInput) {
                weightInput.addEventListener('input', updatePointsDisplay);
            }
            
            const viewUserBtn = document.getElementById('viewUserBtn');
            if (viewUserBtn) {
                viewUserBtn.addEventListener('click', viewUser);
            }
            
            const cancelBtn = document.getElementById('cancelBtn');
            if (cancelBtn) {
                cancelBtn.addEventListener('click', function() {
                    if (confirm('Are you sure you want to cancel? Any unsaved changes will be lost.')) {
                        window.location.href = 'centre_requests.jsp';
                    }
                });
            }
            
            const form = document.getElementById('editRecordForm');
            if (form) {
                form.addEventListener('submit', handleFormSubmit);
            }
        });
        
        // Set max date to today for collection date
        const today = new Date().toISOString().split('T')[0];
        const pickupDateInput = document.getElementById('pickupDate');
        if (pickupDateInput) {
            pickupDateInput.max = today;
        }
    </script>
</body>

</html>