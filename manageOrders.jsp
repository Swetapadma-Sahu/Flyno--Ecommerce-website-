<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    String adminEmail = (String) session.getAttribute("adminEmail");
    if(adminEmail == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Orders</title>
    <style>
        body {
            font-family: 'Segoe UI', sans-serif;
            margin: 0;
            padding: 20px;
            background: linear-gradient(135deg, #e6f0ff, #f9fbff);
            color: #2c3e50;
        }

        h2 {
            text-align: center;
            color: #34495e;
            margin-bottom: 30px;
        }

        .order-card {
            background: linear-gradient(145deg, #ffffff, #f0f4ff);
            border-radius: 15px;
            padding: 20px;
            margin-bottom: 25px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.08);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }

        .order-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.15);
        }

        .order-card h3 {
            margin: 0 0 10px 0;
            color: #2980b9;
        }

        .order-card p {
            margin: 5px 0;
            color: #555;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 12px;
            border-radius: 10px;
            overflow: hidden;
            box-shadow: 0 4px 10px rgba(0,0,0,0.05);
        }

        th, td {
            padding: 10px;
            text-align: center;
            border: 1px solid #ddd;
        }

        th {
            background: #2980b9;
            color: #fff;
        }

        tr:nth-child(even) {
            background: #f5f7fa;
        }

        .status-form {
            margin-top: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }

        select {
            padding: 6px 10px;
            border-radius: 6px;
            border: 1px solid #ccc;
            font-size: 1em;
        }

        button {
            padding: 6px 14px;
            border: none;
            border-radius: 6px;
            background: #2980b9;
            color: #fff;
            cursor: pointer;
            font-weight: bold;
            transition: 0.3s;
        }

        button:hover {
            background: #1a5276;
        }

        @media(max-width: 768px){
            .status-form {
                flex-direction: column;
            }
            select, button {
                width: 100%;
            }
        }
    </style>
</head>
<body>
    <h2>Manage Orders</h2>

    <%
        try(Connection conn = DBConnection.getConnection()){
            String sql = "SELECT * FROM orders ORDER BY order_date DESC";
            try(PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery()){
                boolean hasOrders = false;
                while(rs.next()){
                    hasOrders = true;
                    int orderId = rs.getInt("id");
                    String email = rs.getString("user_email");
                    String address = rs.getString("address");
                    String payment = rs.getString("payment_method");
                    double total = rs.getDouble("total");
                    Timestamp date = rs.getTimestamp("order_date");
                    String status = rs.getString("status");
    %>
        <div class="order-card">
            <h3>Order ID: <%= orderId %></h3>
            <p><b>User:</b> <%= email %></p>
            <p><b>Date:</b> <%= date %></p>
            <p><b>Address:</b> <%= address %></p>
            <p><b>Payment:</b> <%= payment %></p>
            <p><b>Total:</b> ? <%= total %></p>
            <p><b>Status:</b> <%= (status!=null ? status : "Pending") %></p>

            <table>
                <tr>
                    <th>Product</th>
                    <th>Price (?)</th>
                    <th>Qty</th>
                    <th>Subtotal (?)</th>
                </tr>
                <%
                    String itemSql = "SELECT oi.*, p.name FROM order_items oi JOIN products p ON oi.product_id=p.id WHERE oi.order_id=?";
                    try(PreparedStatement ps2 = conn.prepareStatement(itemSql)){
                        ps2.setInt(1, orderId);
                        try(ResultSet rs2 = ps2.executeQuery()){
                            while(rs2.next()){
                                String pname = rs2.getString("name");
                                double price = rs2.getDouble("price");
                                int qty = rs2.getInt("quantity");
                                double subtotal = price*qty;
                %>
                <tr>
                    <td><%= pname %></td>
                    <td><%= price %></td>
                    <td><%= qty %></td>
                    <td><%= subtotal %></td>
                </tr>
                <% } } } %>
            </table>

            <!-- Status Update -->
            <form class="status-form" action="updateOrderStatus.jsp" method="post">
                <input type="hidden" name="orderId" value="<%= orderId %>">
                <label for="status">Update Status:</label>
                <select name="status">
                    <option value="Pending" <%= "Pending".equals(status)?"selected":"" %>>Pending</option>
                    <option value="Shipped" <%= "Shipped".equals(status)?"selected":"" %>>Shipped</option>
                    <option value="Delivered" <%= "Delivered".equals(status)?"selected":"" %>>Delivered</option>
                </select>
                <button type="submit">Update</button>
            </form>
        </div>
    <%
                }
                if(!hasOrders){
                    out.println("<p style='text-align:center; color:blue;'>No orders found.</p>");
                }
            }
        } catch(Exception e){
            out.println("<p style='color:red;'>Error: "+e.getMessage()+"</p>");
        }
    %>
</body>
</html>
