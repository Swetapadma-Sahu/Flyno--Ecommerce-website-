<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String adminEmail = (String) session.getAttribute("adminEmail");
    if (adminEmail == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    // Delete user if deleteId parameter exists
    String deleteId = request.getParameter("deleteId");
    if (deleteId != null) {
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
    <title>Manage Users</title>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400;600&display=swap');

        body {
            font-family: 'Poppins', sans-serif;
            margin: 0;
            padding: 0;
            background: linear-gradient(135deg, #d0e7ff, #f9fbff);
            color: #2c3e50;
        }

        .navbar {
            background: #2c5282;
            padding: 15px;
            text-align: center;
            box-shadow: 0 4px 8px rgba(0,0,0,0.1);
        }

        .navbar a {
            color: #fff;
            margin: 0 20px;
            text-decoration: none;
            font-weight: 600;
            transition: 0.3s;
        }

        .navbar a:hover {
            color: #ffd700;
        }

        h1 {
            text-align: center;
            margin: 30px 0;
            color: #34495e;
        }

        .table-container {
            width: 90%;
            max-width: 900px;
            margin: 20px auto;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #ffffff;
            border-radius: 12px;
            overflow: hidden;
            box-shadow: 0 8px 20px rgba(0,0,0,0.1);
        }

        th, td {
            padding: 15px;
            text-align: center;
        }

        th {
            background: #2980b9;
            color: #fff;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        tr:nth-child(even) {
            background: #f5f7fa;
        }

        tr:hover {
            background: #e0f0ff;
        }

        .delete-btn {
            background: #e53e3e;
            color: white;
            padding: 8px 15px;
            border-radius: 8px;
            text-decoration: none;
            transition: 0.3s ease;
        }

        .delete-btn:hover {
            background: #c53030;
        }

        @media(max-width: 768px){
            .navbar a {
                display: block;
                margin: 10px 0;
            }
            th, td {
                padding: 10px;
            }
        }
    </style>
</head>
<body>
    <div class="navbar">
        <a href="adminDashboard.jsp">Dashboard</a>
        <a href="manageProducts.jsp">Products</a>
        <a href="manageOrders.jsp">Orders</a>
        <a href="manageUsers.jsp">Users</a>
        <a href="adminLogout.jsp">Logout</a>
    </div>

    <h1>Manage Users</h1>

    <div class="table-container">
        <table>
            <tr>
                <th>ID</th>
                <th>Email</th>
                <th>Action</th>
            </tr>

            <%
                try (Connection conn = DBConnection.getConnection();
                     Statement stmt = conn.createStatement();
                     ResultSet rs = stmt.executeQuery("SELECT id, email FROM users")) {

                    boolean hasUsers = false;
                    while (rs.next()) {
                        hasUsers = true;
            %>
            <tr>
                <td><%= rs.getInt("id") %></td>
                <td><%= rs.getString("email") %></td>
                <td>
                    <a class="delete-btn" href="manageUsers.jsp?deleteId=<%= rs.getInt("id") %>"
                       onclick="return confirm('Are you sure you want to delete this user?')">Delete</a>
                </td>
            </tr>
            <%
                    }
                    if (!hasUsers) {
            %>
            <tr>
                <td colspan="3" style="text-align:center; color:#666;">No users found.</td>
            </tr>
            <%
                    }
                } catch (Exception e) {
                    out.println("<tr><td colspan='3' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
                }
            %>
        </table>
    </div>
</body>
</html>
