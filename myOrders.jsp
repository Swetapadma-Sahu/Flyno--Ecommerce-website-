<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>My Orders - Fynlo</title>
<style>
/* Global Styles */
body {
    font-family: 'Poppins', sans-serif;
    background: radial-gradient(circle at top left, #1e3c72, #2a5298);
    color: #fff;
    min-height: 100vh;
    padding: 20px;
    margin: 0;
}

/* Navbar */
.navbar {
    width:95%;
    margin: 0 auto 40px auto;
    padding:15px 30px;
    display:flex;
    justify-content:center;
    gap:25px;
    background: rgba(255,255,255,0.15);
    backdrop-filter: blur(12px);
    border-radius:25px;
    box-shadow:0 12px 30px rgba(0,0,0,0.15);
}
.navbar a {
    color:#fff;
    text-decoration:none;
    font-weight:600;
    padding:10px 20px;
    border-radius:15px;
    transition: all 0.3s ease, transform 0.3s ease;
}
.navbar a:hover { 
    background: rgba(255,255,255,0.25); 
    color:#ffdf7e;
    transform: scale(1.1) rotate(-2deg);
}

/* Page title */
h2 {
    text-align:center;
    margin:20px 0 40px 0;
    font-size:2.5em;
    background: linear-gradient(90deg,#4facfe,#00f2fe,#ffcc33);
    -webkit-background-clip:text;
    -webkit-text-fill-color:transparent;
}

/* Container */
.container { width: 90%; max-width: 1000px; margin:auto; }

/* Order Card */
.order-block {
    background: rgba(255,255,255,0.05);
    backdrop-filter: blur(12px);
    border-radius: 20px;
    padding: 25px;
    margin-bottom: 30px;
    box-shadow: 0 10px 25px rgba(0,0,0,0.2);
    transition: transform 0.3s, box-shadow 0.3s;
}
.order-block:hover {
    transform: translateY(-5px);
    box-shadow: 0 15px 35px rgba(0,0,0,0.3);
}
.order-block h3 {
    font-size: 1.4rem;
    margin-bottom: 12px;
    display:flex;
    align-items:center;
    gap: 12px;
}
.status {
    padding:5px 12px;
    border-radius:15px;
    font-weight:600;
    font-size:0.85rem;
    text-transform: uppercase;
    display:inline-block;
    transition: transform 0.3s, box-shadow 0.3s;
}
.status.pending { background:#f59e0b; color:#fff; animation: glow-pending 1.5s infinite alternate; }
.status.shipped { background:#3b82f6; color:#fff; }
.status.delivered { background:#10b981; color:#fff; }
.status.cancelled { background:#ef4444; color:#fff; }

/* Glow animation for pending */
@keyframes glow-pending {
    0% { box-shadow: 0 0 5px #f59e0b, 0 0 10px #f59e0b; transform: scale(1); }
    50% { box-shadow: 0 0 15px #f59e0b, 0 0 25px #f59e0b; transform: scale(1.05); }
    100% { box-shadow: 0 0 5px #f59e0b, 0 0 10px #f59e0b; transform: scale(1); }
}

/* Order Table */
table {
    width:100%;
    border-collapse:collapse;
    margin-top:18px;
    border-radius:12px;
    overflow:hidden;
    box-shadow: 0 6px 18px rgba(0,0,0,0.1);
}
th, td { padding:14px; text-align:center; }
th { background: linear-gradient(90deg,#4facfe,#00f2fe); color:#fff; font-weight:600; }
td { background: rgba(255,255,255,0.05); color:#e0e0e0; }
tr:nth-child(even) td { background: rgba(255,255,255,0.02); }
tr:hover td { background: rgba(255,255,255,0.15); transition:0.3s; }

/* Progress Tracker */
.progress-container {
    display:flex;
    justify-content:space-between;
    margin:20px 0;
    position: relative;
}
.progress-container::before {
    content:'';
    position:absolute;
    top:50%;
    left:10%;
    width:80%;
    height:4px;
    background: rgba(255,255,255,0.3);
    transform:translateY(-50%);
    z-index:0;
}
.progress-step {
    position: relative;
    z-index:1;
    width:20px;
    height:20px;
    background:#ccc;
    border-radius:50%;
    text-align:center;
    line-height:20px;
    color:#fff;
    font-size:0.75rem;
    transition: all 0.3s ease;
}
.progress-step.active { background:#10b981; box-shadow:0 0 10px #10b981; }
.progress-step.pending { background:#f59e0b; box-shadow:0 0 10px #f59e0b; animation: glow-pending 1.5s infinite alternate; }

/* Links */
a { color:#00f2fe; text-decoration:none; font-weight:600; }
a:hover { color:#ffcc33; text-decoration:underline; }

/* Messages */
.info { text-align:center; font-size:1.1rem; color:#00f2fe; }
.error { text-align:center; font-size:1.1rem; color:#ef4444; }

/* Responsive */
@media(max-width:768px){
    .container { width:95%; padding:15px; }
    table, th, td { font-size:13px; }
    .order-block { padding:20px; }
    .progress-container { margin:15px 0; }
}
</style>
</head>
<body>

<div class="navbar">
    <a href="index.jsp">Home</a>
    <a href="products.jsp">Products</a>
    <a href="cart.jsp">Cart</a>
    <a href="myOrders.jsp">My Orders</a>
    <a href="logout.jsp">Logout</a>
</div>

<div class="container">
<h2>My Orders</h2>

<%
String email = (String) session.getAttribute("userEmail"); 
if(email==null){
    out.println("<p class='error'>⚠ Please <a href='login.jsp'>login</a> to view your orders.</p>");
} else {
    try(Connection conn = DBConnection.getConnection()){
        String sql = "SELECT * FROM orders WHERE user_email=? ORDER BY order_date DESC";
        try(PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setString(1,email);
            try(ResultSet rs = ps.executeQuery()){
                boolean hasOrders=false;
                while(rs.next()){
                    hasOrders=true;
                    int orderId=rs.getInt("id");
                    String addr=rs.getString("address");
                    String payment=rs.getString("payment_method");
                    double total=rs.getDouble("total");
                    Timestamp date=rs.getTimestamp("order_date");
                    String status=rs.getString("status").trim();
%>

<div class="order-block">
    <h3>🛒 Order ID: <%=orderId%> 
        <span class="status <%=status.toLowerCase()%>"><%=status%></span>
    </h3>
    <p><b>Date:</b> <%=date%></p>
    <p><b>Address:</b> <%=addr%></p>
    <p><b>Payment:</b> <%=payment%></p>
    <p><b>Total:</b> ₹ <%=total%></p>

    <!-- Progress Tracker -->
    <div class="progress-container">
        <div class="progress-step <%=status.equalsIgnoreCase("Pending")?"pending":(status.equalsIgnoreCase("Shipped")||status.equalsIgnoreCase("Delivered")?"active":"")%>">1</div>
        <div class="progress-step <%=status.equalsIgnoreCase("Shipped")||status.equalsIgnoreCase("Delivered")?"active":""%>">2</div>
        <div class="progress-step <%=status.equalsIgnoreCase("Delivered")?"active":""%>">3</div>
    </div>

    <!-- Order Items -->
    <table>
        <tr>
            <th>Product</th>
            <th>Price (₹)</th>
            <th>Quantity</th>
            <th>Subtotal (₹)</th>
        </tr>
        <%
        String itemSql = "SELECT oi.*, p.name FROM order_items oi JOIN products p ON oi.product_id=p.id WHERE oi.order_id=?";
        try(PreparedStatement ps2 = conn.prepareStatement(itemSql)){
            ps2.setInt(1,orderId);
            try(ResultSet rs2 = ps2.executeQuery()){
                while(rs2.next()){
                    String pname = rs2.getString("name");
                    double price = rs2.getDouble("price");
                    int qty = rs2.getInt("quantity");
                    double subtotal = price * qty;
        %>
        <tr>
            <td><%=pname%></td>
            <td>₹<%=price%></td>
            <td><%=qty%></td>
            <td>₹<%=subtotal%></td>
        </tr>
        <%
                }
            }
        }
        %>
    </table>
</div>

<%
                }
                if(!hasOrders){
                    out.println("<p class='info'>ℹ You have no orders yet. <a href='products.jsp'>Start Shopping</a></p>");
                }
            }
        }
    }catch(Exception e){
        out.println("<p class='error'>Error: "+e.getMessage()+"</p>");
    }
}
%>

</div>
</body>
</html>
