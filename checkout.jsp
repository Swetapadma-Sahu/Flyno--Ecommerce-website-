<%@ page import="java.util.*,java.sql.*,com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null) { response.sendRedirect("login.jsp"); return; }

    Map<Integer,Integer> cart = (Map<Integer,Integer>) session.getAttribute("cart");
    if(cart == null || cart.isEmpty()) { response.sendRedirect("cart.jsp"); return; }

    double grandTotal = 0.0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Checkout - Confirm Order</title>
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

/* Page title */
h2 {
    text-align:center;
    margin:30px 0;
    font-size:2.5em;
    background: linear-gradient(90deg, #4facfe, #00f2fe, #ffcc33);
    -webkit-background-clip:text;
    -webkit-text-fill-color:transparent;
}

/* Table styling */
table {
    width:90%;
    margin:auto;
    border-collapse: collapse;
    border-radius: 20px;
    overflow: hidden;
    box-shadow:0 8px 30px rgba(0,0,0,0.2);
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(10px);
}

th, td {
    padding:14px;
    text-align:center;
    color:#fff;
    font-size:1em;
}

th {
    background: linear-gradient(135deg,#4facfe,#00f2fe,#ffcc33);
    color:#1a1a1a;
    font-weight:600;
}

tr:nth-child(even) td {
    background: rgba(255,255,255,0.05);
}

tr:hover td {
    background: rgba(255,255,255,0.15);
    transition:0.3s;
}

/* Form card */
form {
    width: 90%;
    max-width: 600px;
    margin: 40px auto 0;
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(15px);
    border-radius:25px;
    padding:25px 30px;
    box-shadow:0 15px 40px rgba(0,0,0,0.25);
}

label {
    display:block;
    font-weight:600;
    margin-top:15px;
    margin-bottom:8px;
    color:#fff;
    font-size:1em;
}

textarea, select {
    width:100%;
    padding:12px;
    border-radius:12px;
    border:none;
    outline:none;
    font-size:1em;
    margin-top:5px;
    background: rgba(255,255,255,0.15);
    color:#fff;
}

textarea::placeholder {
    color: #e0e0e0;
}

/* Button */
.btn {
    display:inline-block;
    padding:14px 30px;
    margin-top:25px;
    background: linear-gradient(45deg,#4facfe,#00f2fe,#ffcc33);
    color:#1a1a1a;
    font-weight:600;
    border:none;
    border-radius:50px;
    font-size:1em;
    cursor:pointer;
    transition: all 0.3s ease, transform 0.3s ease, box-shadow 0.3s ease;
}

.btn:hover {
    transform: scale(1.08) translateY(-2px);
    box-shadow: 0 0 15px #4facfe, 0 0 25px #00f2fe, 0 0 35px #ffcc33;
}

/* Responsive */
@media(max-width:768px){
    table { width:95%; }
    form { width:95%; padding:20px; }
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

<h2>Confirm Your Order</h2>

<table>
<tr><th>Product</th><th>Quantity</th><th>Price (₹)</th><th>Total (₹)</th></tr>
<%
    try(Connection conn = DBConnection.getConnection()) {
        for(Map.Entry<Integer,Integer> entry : cart.entrySet()){
            int pid = entry.getKey();
            int qty = entry.getValue();

            PreparedStatement ps = conn.prepareStatement("SELECT name, price FROM products WHERE id=?");
            ps.setInt(1, pid);
            ResultSet rs = ps.executeQuery();
            if(rs.next()){
                String name = rs.getString("name");
                double price = rs.getDouble("price");
                double total = price * qty;
                grandTotal += total;
%>
<tr>
    <td><%=name%></td>
    <td><%=qty%></td>
    <td>₹<%=price%></td>
    <td>₹<%=total%></td>
</tr>
<%
            }
            rs.close(); ps.close();
        }
    } catch(Exception e){ out.println("<tr><td colspan='4'>Error: "+e.getMessage()+"</td></tr>"); }
%>
<tr><th colspan="3">Grand Total</th><th>₹<%=grandTotal%></th></tr>
</table>

<form action="placeOrder.jsp" method="post">
    <label>Shipping Address:</label>
    <textarea name="address" rows="3" placeholder="Enter your full address" required></textarea>

    <label>Payment Method:</label>
    <select name="payment" required>
        <option value="Cash on Delivery">Cash on Delivery</option>
        <option value="Online Payment">Online Payment</option>
    </select>

    <button type="submit" class="btn">Confirm & Pay</button>
</form>

</body>
</html>
