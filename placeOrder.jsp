<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null){
        response.sendRedirect("login.jsp");
        return;
    }

    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if(cart == null || cart.isEmpty()){
        response.sendRedirect("cart.jsp");
        return;
    }

    String address = request.getParameter("address");
    String payment = request.getParameter("payment");

    int orderId = 0;
    double grandTotal = 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Order Confirmation</title>
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }

/* Body */
body {
    background: radial-gradient(circle at top left, #1e3c72, #2a5298);
    color: #fff;
    min-height: 100vh;
    padding: 20px;
}

/* Navbar */
.navbar {
    width:95%;
    margin:20px auto;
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

/* Container */
.container {
    max-width: 900px;
    margin: 40px auto;
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(15px);
    border-radius:25px;
    padding:40px 30px;
    box-shadow:0 15px 40px rgba(0,0,0,0.25);
    text-align:center;
}

/* Header */
.container h1 {
    font-size:2.4rem;
    background: linear-gradient(90deg,#4facfe,#00f2fe,#ffcc33);
    -webkit-background-clip:text;
    -webkit-text-fill-color:transparent;
    margin-bottom:15px;
}
.order-id {
    font-size:1.3rem;
    color:#ffdf7e;
    font-weight:bold;
    margin-bottom:30px;
}

/* Product cards */
.product-card {
    background: rgba(255,255,255,0.15);
    backdrop-filter: blur(15px);
    border-radius:20px;
    padding:20px 25px;
    margin-bottom:20px;
    box-shadow:0 12px 30px rgba(0,0,0,0.2);
    transition: transform 0.3s, box-shadow 0.3s;
}
.product-card:hover {
    transform: translateY(-5px);
    box-shadow:0 20px 40px rgba(0,0,0,0.3);
}
.product-card h3 {
    font-size:1.3rem;
    margin-bottom:8px;
    color:#fff;
}
.product-card p {
    font-size:1rem;
    margin-bottom:5px;
    color:#f0f0f0;
}
.total-card {
    background: rgba(255,255,255,0.25);
    backdrop-filter: blur(20px);
    border-radius:25px;
    padding:25px;
    text-align:center;
    margin-top:20px;
    box-shadow:0 0 20px #ffdf7e, 0 0 40px #4facfe, 0 0 60px #00f2fe;
}

/* Buttons */
.btn {
    display:inline-block;
    padding:12px 30px;
    margin:10px;
    font-weight:600;
    font-size:1em;
    border:none;
    border-radius:50px;
    cursor:pointer;
    background: linear-gradient(45deg,#4facfe,#00f2fe,#ffcc33);
    color:#1a1a1a;
    transition: all 0.3s ease, transform 0.3s ease, box-shadow 0.3s ease;
}
.btn:hover {
    transform: scale(1.08) translateY(-2px);
    box-shadow:0 0 15px #4facfe,0 0 25px #00f2fe,0 0 35px #ffcc33;
}

/* Responsive */
@media(max-width:768px){
    .container { padding:25px 20px; }
    .container h1 { font-size:2rem; }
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

<%
    try (Connection conn = DBConnection.getConnection()) {
        conn.setAutoCommit(false);

        // Calculate grand total
        for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
            int pid = entry.getKey();
            int qty = entry.getValue();
            try (PreparedStatement ps = conn.prepareStatement("SELECT price,name FROM products WHERE id=?")) {
                ps.setInt(1, pid);
                try (ResultSet rs = ps.executeQuery()) {
                    if(rs.next()) grandTotal += rs.getDouble("price") * qty;
                }
            }
        }

        // Insert order
        try (PreparedStatement psOrder = conn.prepareStatement(
            "INSERT INTO orders(user_email,address,payment_method,total) VALUES(?,?,?,?)",
            Statement.RETURN_GENERATED_KEYS
        )) {
            psOrder.setString(1, userEmail);
            psOrder.setString(2, address);
            psOrder.setString(3, payment);
            psOrder.setDouble(4, grandTotal);
            psOrder.executeUpdate();

            try (ResultSet rsOrder = psOrder.getGeneratedKeys()) {
                if(rsOrder.next()) orderId = rsOrder.getInt(1);
            }
        }

        // Insert order_items
        for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
            int pid = entry.getKey();
            int qty = entry.getValue();
            double price = 0;
            try (PreparedStatement psPrice = conn.prepareStatement("SELECT price FROM products WHERE id=?")) {
                psPrice.setInt(1, pid);
                try (ResultSet rsPrice = psPrice.executeQuery()) {
                    if(rsPrice.next()) price = rsPrice.getDouble("price");
                }
            }

            try (PreparedStatement psItem = conn.prepareStatement(
                "INSERT INTO order_items(order_id,product_id,quantity,price) VALUES(?,?,?,?)"
            )) {
                psItem.setInt(1, orderId);
                psItem.setInt(2, pid);
                psItem.setInt(3, qty);
                psItem.setDouble(4, price);
                psItem.executeUpdate();
            }
        }

        conn.commit();
        session.removeAttribute("cart");
%>

<div class="container">
    <h1>🎉 Order Placed Successfully!</h1>
    <p class="order-id">Your Order ID is <strong><%=orderId%></strong></p>

    <%
        for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
            int pid = entry.getKey();
            int qty = entry.getValue();
            double price = 0;
            String name = "";
            try (PreparedStatement psPrice = conn.prepareStatement("SELECT price,name FROM products WHERE id=?")) {
                psPrice.setInt(1, pid);
                try (ResultSet rsPrice = psPrice.executeQuery()) {
                    if(rsPrice.next()){
                        price = rsPrice.getDouble("price");
                        name = rsPrice.getString("name");
                    }
                }
            }
            double total = price * qty;
    %>
    <div class="product-card">
        <h3><%=name%></h3>
        <p>Quantity: <%=qty%></p>
        <p>Price: ₹<%=price%></p>
        <p>Subtotal: ₹<%=total%></p>
    </div>
    <% } %>

    <div class="total-card">
        <h3>Grand Total: ₹<%=grandTotal%></h3>
    </div>

    <a href="products.jsp" class="btn">Continue Shopping</a>
    <a href="myOrders.jsp" class="btn">View Orders</a>
</div>

<%
    } catch(Exception e){
        out.println("<p style='color:red; text-align:center; margin-top:50px;'>Error placing order: "+e.getMessage()+"</p>");
        e.printStackTrace();
    }
%>
</body>
</html>
