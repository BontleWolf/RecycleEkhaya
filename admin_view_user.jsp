<%-- 
    File: admin_users_list.jsp
    Admin Users List Page - Excludes current admin from list
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.sql.*"%>
<%@page import="za.ac.tut.db.DBManager"%>

<%
    // SESSION CHECK - Redirect to login if not authenticated
    Integer adminId = (Integer) session.getAttribute("userId");
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");
    
    if (adminId == null || userName == null) {
        response.sendRedirect("login.html");
        return;
    }
    
    // Check if user is admin
    if (!"admin".equalsIgnoreCase(userRole)) {
        response.sendRedirect("household_user_dashboard.jsp");
        return;
    }
    
    // Get first name
    String firstName = userName;
    if (userName != null && userName.contains(" ")) {
        firstName = userName.substring(0, userName.indexOf(" "));
    }
    
    // Handle delete action
    String deleteUserId = request.getParameter("deleteId");
    String deleteMessage = null;
    String deleteError = null;
    
    if (deleteUserId != null && !deleteUserId.isEmpty()) {
        int idToDelete = Integer.parseInt(deleteUserId);
        
        // Don't allow admin to delete themselves
        if (idToDelete == adminId) {
            deleteError = "You cannot delete your own admin account!";
        } else {
            Connection delConn = null;
            PreparedStatement delPs = null;
            
            try {
                delConn = DBManager.getConnection();
                delConn.setAutoCommit(false);
                
                // First, get the role to know which table to delete from
                String getRoleSql = "SELECT role FROM USERS WHERE user_id = ?";
                delPs = delConn.prepareStatement(getRoleSql);
                delPs.setInt(1, idToDelete);
                ResultSet rs = delPs.executeQuery();
                
                if (rs.next()) {
                    String role = rs.getString("role");
                    rs.close();
                    delPs.close();
                    
                    // Delete from role-specific table first (due to foreign keys)
                    if ("household_user".equalsIgnoreCase(role)) {
                        String deleteHouseholdSql = "DELETE FROM HOUSEHOLD_USER WHERE user_id = ?";
                        delPs = delConn.prepareStatement(deleteHouseholdSql);
                        delPs.setInt(1, idToDelete);
                        delPs.executeUpdate();
                        delPs.close();
                    } else if ("recycle_centre".equalsIgnoreCase(role)) {
                        String deleteCentreSql = "DELETE FROM RECYCLE_CENTRE WHERE user_id = ?";
                        delPs = delConn.prepareStatement(deleteCentreSql);
                        delPs.setInt(1, idToDelete);
                        delPs.executeUpdate();
                        delPs.close();
                    } else if ("admin".equalsIgnoreCase(role)) {
                        String deleteAdminSql = "DELETE FROM ADMIN WHERE user_id = ?";
                        delPs = delConn.prepareStatement(deleteAdminSql);
                        delPs.setInt(1, idToDelete);
                        delPs.executeUpdate();
                        delPs.close();
                    }
                    
                    // Delete from WALLET if exists
                    String deleteWalletSql = "DELETE FROM WALLET WHERE household_user_id = ?";
                    delPs = delConn.prepareStatement(deleteWalletSql);
                    delPs.setInt(1, idToDelete);
                    delPs.executeUpdate();
                    delPs.close();
                    
                    // Finally delete from USERS table
                    String deleteUserSql = "DELETE FROM USERS WHERE user_id = ?";
                    delPs = delConn.prepareStatement(deleteUserSql);
                    delPs.setInt(1, idToDelete);
                    int rowsDeleted = delPs.executeUpdate();
                    delPs.close();
                    
                    if (rowsDeleted > 0) {
                        delConn.commit();
                        deleteMessage = "User successfully deleted!";
                    } else {
                        delConn.rollback();
                        deleteError = "Failed to delete user.";
                    }
                } else {
                    deleteError = "User not found.";
                }
                
            } catch (Exception e) {
                try {
                    if (delConn != null) delConn.rollback();
                } catch (SQLException ex) {}
                deleteError = "Error deleting user: " + e.getMessage();
                e.printStackTrace();
            } finally {
                try { if (delPs != null) delPs.close(); } catch (SQLException e) {}
                try { if (delConn != null) delConn.close(); } catch (SQLException e) {}
            }
        }
    }
    
    // Variables for pagination
    int currentPage = 1;
    int recordsPerPage = 15;
    String pageParam = request.getParameter("page");
    if (pageParam != null && !pageParam.isEmpty()) {
        currentPage = Integer.parseInt(pageParam);
    }
    int offset = (currentPage - 1) * recordsPerPage;
    int totalRecords = 0;
    int totalPages = 0;
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Recycle Ekhaya — Users List</title>

    <!-- Google Fonts -->
    <link rel="preconnect" href="https://fonts.googleapis.com" />
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet" />

    <!-- Local CSS file -->
    <link rel="stylesheet" href="styling/Household_user_dashboard.css" />

    <style>
        body {
            background: #1a1d21;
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

        .users-container {
            width: 100%;
            max-width: 1200px;
            margin: 0 auto;
        }

        .users-header {
            text-align: left;
            margin-bottom: 24px;
        }

        .users-header h1 {
            font-size: 28px;
            font-weight: 700;
            color: #ffffff;
            margin-bottom: 8px;
        }

        .users-header p {
            font-size: 14px;
            color: #cbd5e1;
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

        .table-responsive {
            overflow-x: auto;
        }

        .pickup-table {
            min-width: 800px;
            width: 100%;
            border-collapse: collapse;
        }

        .pickup-table th {
            text-align: left;
            padding: 12px 16px;
            background: #f9faf7;
            color: #597226;
            font-size: 12px;
            font-weight: 600;
            border-bottom: 1px solid #eef2f6;
        }

        .pickup-table td {
            padding: 12px 16px;
            border-bottom: 1px solid #eef2f6;
            color: #333;
            font-size: 13px;
        }

        .pickup-table tr:hover {
            background: #f9faf7;
        }

        .action-buttons {
            display: flex;
            gap: 8px;
            flex-wrap: wrap;
        }

        .btn-view {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            border-radius: 20px;
            padding: 6px 14px;
            font-size: 12px;
            font-weight: 600;
            transition: all 0.2s ease;
            text-decoration: none;
            cursor: pointer;
            background: #2196f3;
            color: white;
            border: none;
        }

        .btn-view:hover {
            background: #1976d2;
            transform: translateY(-1px);
        }

        .btn-delete {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            border-radius: 20px;
            padding: 6px 14px;
            font-size: 12px;
            font-weight: 600;
            transition: all 0.2s ease;
            text-decoration: none;
            cursor: pointer;
            background: #f44336;
            color: white;
            border: none;
        }

        .btn-delete:hover {
            background: #d32f2f;
            transform: translateY(-1px);
        }

        .back-link {
            display: inline-block;
            margin-top: 24px;
            color: #597226;
            text-decoration: none;
            font-size: 13px;
            font-weight: 600;
        }

        .back-link:hover {
            text-decoration: underline;
        }

        .pagination {
            display: flex;
            justify-content: center;
            gap: 10px;
            margin-top: 20px;
            padding: 20px;
        }

        .pagination a {
            padding: 8px 14px;
            background: #597226;
            color: white;
            text-decoration: none;
            border-radius: 6px;
            font-size: 13px;
        }

        .pagination a:hover {
            background: #3d5119;
        }

        .pagination .active {
            background: #3d5119;
        }

        .role-badge {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 600;
        }

        .role-household {
            background: #e3f2fd;
            color: #1976d2;
        }

        .role-centre {
            background: #e8f5e9;
            color: #2e7d32;
        }

        .role-admin {
            background: #fff3e0;
            color: #ff9800;
        }

        .alert-success {
            background: #e8f5e9;
            color: #2e7d32;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            text-align: center;
        }

        .alert-error {
            background: #ffebee;
            color: #c62828;
            padding: 12px 16px;
            border-radius: 8px;
            margin-bottom: 20px;
            text-align: center;
        }
        
        .current-admin-row {
            background: #fff3e0 !important;
            opacity: 0.7;
        }
        
        .current-admin-badge {
            display: inline-block;
            padding: 2px 8px;
            background: #ff9800;
            color: white;
            border-radius: 12px;
            font-size: 10px;
            font-weight: 600;
            margin-left: 8px;
        }
    </style>
</head>

<body>
    <div class="main no-sidebar">
        <main class="content">
            <div class="users-container">
                <div class="page-brand">
                    <div class="logo-icon">♻️</div>
                    <div>
                        <h2 class="brand-title">Recycle Ekhaya</h2>
                        <p class="brand-subtitle">Users List</p>
                    </div>
                </div>

                <div class="users-header">
                    <h1>All Registered Users</h1>
                    <p>View and manage all user accounts in the system. <strong>Note: Your own admin account is hidden from this list.</strong></p>
                </div>

                <% if (deleteMessage != null) { %>
                    <div class="alert-success">
                        ✓ <%= deleteMessage %>
                    </div>
                <% } %>
                
                <% if (deleteError != null) { %>
                    <div class="alert-error">
                        ✗ <%= deleteError %>
                    </div>
                <% } %>

                <div class="card">
                    <div class="card-header">
                        <span class="card-title">Users</span>
                        <a href="admin_users_list.jsp" class="card-action">Refresh →</a>
                    </div>
                    <div class="table-responsive">
                        <table class="pickup-table">
                            <thead>
                                <tr>
                                    <th>User ID</th>
                                    <th>Email Address</th>
                                    <th>Role</th>
                                    <th>Date Created</th>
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
                                        
                                        // Get total count for pagination (excluding current admin)
                                        String countSql = "SELECT COUNT(*) as total FROM USERS WHERE user_id != ?";
                                        ps = conn.prepareStatement(countSql);
                                        ps.setInt(1, adminId);
                                        rs = ps.executeQuery();
                                        if (rs.next()) {
                                            totalRecords = rs.getInt("total");
                                            totalPages = (int) Math.ceil((double) totalRecords / recordsPerPage);
                                        }
                                        rs.close();
                                        ps.close();
                                        
                                        // Get users with pagination (excluding current admin)
                                        String usersSql = "SELECT user_id, email_address, role, date_created FROM USERS WHERE user_id != ? ORDER BY user_id DESC LIMIT ? OFFSET ?";
                                        ps = conn.prepareStatement(usersSql);
                                        ps.setInt(1, adminId);
                                        ps.setInt(2, recordsPerPage);
                                        ps.setInt(3, offset);
                                        rs = ps.executeQuery();
                                        
                                        boolean hasUsers = false;
                                        while (rs.next()) {
                                            hasUsers = true;
                                            int uid = rs.getInt("user_id");
                                            String email = rs.getString("email_address");
                                            String role = rs.getString("role");
                                            String dateCreated = rs.getString("date_created");
                                            
                                            String roleClass = "";
                                            if ("household_user".equalsIgnoreCase(role)) {
                                                roleClass = "role-household";
                                            } else if ("recycle_centre".equalsIgnoreCase(role)) {
                                                roleClass = "role-centre";
                                            } else if ("admin".equalsIgnoreCase(role)) {
                                                roleClass = "role-admin";
                                            }
                                %>
                                <tr>
                                    <td><a href="admin_view_user.jsp?userId=<%= uid %>&role=<%= role %>" style="color: #333; text-decoration: none; font-weight: 500;"><%= uid %></a></a></td>
                                    <td><%= email %></a></a></a></a></td>
                                    <td><span class="role-badge <%= roleClass %>"><%= role %></span></a></a></a></a></td>
                                    <td><%= dateCreated %></a></a></a></a></td>
                                    <td class="action-cell">
                                        <div class="action-buttons">
                                            <a href="admin_view_user.jsp?userId=<%= uid %>&role=<%= role %>" class="btn-view">👁️ View Details</a>
                                            <a href="javascript:void(0);" onclick="confirmDelete(<%= uid %>, '<%= email %>')" class="btn-delete">🗑️ Delete</a>
                                        </div>
                                    </a></a></a></a></td>
                                </tr>
                                <%
                                        }
                                        if (!hasUsers) {
                                %>
                                <tr>
                                    <td colspan="5" style="text-align: center;">No other users found. You are the only admin.</a></a></a></a></a></a></a></a></td>
                                </tr>
                                <%
                                        }
                                        rs.close();
                                        ps.close();
                                        conn.close();
                                    } catch (Exception e) {
                                        e.printStackTrace();
                                %>
                                <tr>
                                    <td colspan="5" style="text-align: center; color: red;">Error loading users: <%= e.getMessage() %></a></a></a></a></a></a></a></a></td>
                                </tr>
                                <%
                                    }
                                %>
                            </tbody>
                        </table>
                    </div>
                    
                    <!-- Pagination -->
                    <% if (totalPages > 1) { %>
                    <div class="pagination">
                        <% if (currentPage > 1) { %>
                            <a href="admin_users_list.jsp?page=<%= currentPage - 1 %>">← Previous</a>
                        <% } %>
                        
                        <% for (int i = 1; i <= totalPages; i++) { %>
                            <% if (i == currentPage) { %>
                                <a href="admin_users_list.jsp?page=<%= i %>" class="active"><%= i %></a>
                            <% } else { %>
                                <a href="admin_users_list.jsp?page=<%= i %>"><%= i %></a>
                            <% } %>
                        <% } %>
                        
                        <% if (currentPage < totalPages) { %>
                            <a href="admin_users_list.jsp?page=<%= currentPage + 1 %>">Next →</a>
                        <% } %>
                    </div>
                    <% } %>
                </div>
                
                <a href="admin_dashboard.jsp" class="back-link">← Back to Dashboard</a>
            </div>
        </main>
    </div>

    <script>
        function confirmDelete(userId, email) {
            if (confirm(`Are you sure you want to delete user "${email}" (ID: ${userId})?\n\nThis action cannot be undone!`)) {
                window.location.href = "admin_users_list.jsp?deleteId=" + userId;
            }
        }
    </script>
</body>

</html>