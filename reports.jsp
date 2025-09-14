<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String adminEmail = (String) session.getAttribute("adminEmail");
    if(adminEmail == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    String deleteId = request.getParameter("deleteId");
    if(deleteId != null) {
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM users WHERE id=?")) {
            ps.setInt(1, Integer.parseInt(deleteId));
            ps.executeUpdate();
        } catch (Exception e) {
            out.println("<p style='color:red; text-align:center;'>Error deleting user: " + e.getMessage() + "</p>");
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Users Report - Admin</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap');

        body {
            font-family: 'Poppins', sans-serif;
            background: linear-gradient(135deg, #d0e7ff, #f9fbff);
            margin: 0;
            padding: 0;
            color: #2c3e50;
        }

        h2 {
            text-align: center;
            color: #2c5282;
            margin: 40px 0 20px;
        }

        .container {
            width: 95%;
            max-width: 1200px;
            margin: auto;
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
            gap: 25px;
        }

        .user-card {
            background: #ffffff;
            padding: 20px 25px;
            border-radius: 12px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.1);
            transition: transform 0.3s, box-shadow 0.3s;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .user-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.15);
        }

        .user-card h3 {
            margin-top: 0;
            color: #2c5282;
            margin-bottom: 12px;
            font-size: 1.3rem;
        }

        .user-card p {
            margin: 6px 0;
            color: #555;
            font-size: 0.95rem;
        }

        .card-actions {
            margin-top: 15px;
            display: flex;
            justify-content: space-between;
        }

        .btn {
            padding: 8px 14px;
            border-radius: 6px;
            font-weight: 600;
            text-decoration: none;
            text-align: center;
            transition: 0.3s;
        }

        .edit-btn {
            background: #ffb703;
            color: #fff;
        }
        .edit-btn:hover {
            background: #fb8500;
        }

        .delete-btn {
            background: #e53e3e;
            color: #fff;
        }
        .delete-btn:hover {
            background: #c53030;
        }

        .back-link {
            display: block;
            width: max-content;
            margin: 40px auto;
            padding: 10px 18px;
            background: #2c5282;
            color: #fff;
            text-decoration: none;
            border-radius: 8px;
            font-weight: 600;
            text-align: center;
            transition: 0.3s;
        }

        .back-link:hover {
            background: #1a365d;
        }

        @media(max-width: 768px) {
            .container {
                grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
                gap: 15px;
            }
        }
    </style>
</head>
<body>
    <h2>Users Report</h2>
    <div class="container">
        <%
            try (Connection conn = DBConnection.getConnection()) {
                String sql = "SELECT * FROM users ORDER BY id DESC";
                try (PreparedStatement ps = conn.prepareStatement(sql)) {
                    try (ResultSet rs = ps.executeQuery()) {
                        boolean hasUsers = false;
                        while(rs.next()) {
                            hasUsers = true;
        %>
        <div class="user-card">
            <div>
                <h3><%= rs.getString("fullname") %> (#<%= rs.getInt("id") %>)</h3>
                <p><b>Email:</b> <%= rs.getString("email") %></p>
                <p><b>Gender:</b> <%= rs.getString("gender") %></p>
                <p><b>DOB:</b> <%= rs.getDate("dob") %></p>
                <p><b>Phone:</b> <%= rs.getString("phone") %></p>
                <p><b>Address:</b> <%= rs.getString("address") %></p>
                <p><b>Role:</b> <%= rs.getString("role") %></p>
                <p><b>Joined:</b> <%= rs.getTimestamp("created_at") %></p>
            </div>
            <div class="card-actions">
                <a href="editUser.jsp?id=<%= rs.getInt("id") %>" class="btn edit-btn">Edit</a>
                <a href="manageUsers.jsp?deleteId=<%= rs.getInt("id") %>" 
                   class="btn delete-btn" onclick="return confirm('Are you sure you want to delete this user?')">Delete</a>
            </div>
        </div>
        <%
                        }
                        if(!hasUsers) {
                            out.println("<p style='text-align:center; color:#666; grid-column: 1 / -1;'>No users found.</p>");
                        }
                    }
                }
            } catch(Exception e) {
                out.println("<p style='color:red; text-align:center; grid-column: 1 / -1;'>Error: " + e.getMessage() + "</p>");
            }
        %>
    </div>

    <a href="adminDashboard.jsp" class="back-link">← Back to Dashboard</a>
</body>
</html>
