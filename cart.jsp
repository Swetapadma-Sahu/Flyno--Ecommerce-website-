<%@ page import="java.util.*, java.sql.*, com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    if(userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Map<Integer, Integer> cart = (Map<Integer, Integer>) session.getAttribute("cart");
    if(cart == null) cart = new HashMap<>();

    String prodIdStr = request.getParameter("productId");
    String qtyStr = request.getParameter("quantity");
    if(prodIdStr != null && qtyStr != null) {
        int prodId = Integer.parseInt(prodIdStr);
        int qty = Integer.parseInt(qtyStr);
        cart.put(prodId, cart.getOrDefault(prodId, 0) + qty);
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    }

    String removeIdStr = request.getParameter("remove");
    if(removeIdStr != null) {
        int removeId = Integer.parseInt(removeIdStr);
        cart.remove(removeId);
        session.setAttribute("cart", cart);
        response.sendRedirect("cart.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Shopping Cart - Fynlo</title>
<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }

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

/* Product grid for cart items */
.product-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
    gap: 25px;
    width:90%;
    margin:auto;
}

/* Cart card */
.card {
    background: rgba(255,255,255,0.1);
    backdrop-filter: blur(15px);
    border-radius:25px;
    padding:20px;
    box-shadow:0 15px 40px rgba(0,0,0,0.2);
    display:flex;
    flex-direction:column;
    justify-content:space-between;
    transition: transform 0.4s, box-shadow 0.4s;
    position: relative;
    overflow: hidden;
}
.card::before {
    content: '';
    position: absolute;
    top: -50%;
    left: -50%;
    width: 200%;
    height: 200%;
    background: linear-gradient(120deg, rgba(255,255,255,0.1), rgba(255,255,255,0.2), rgba(255,255,255,0));
    transform: rotate(45deg);
    transition: all 0.5s ease;
}
.card:hover::before {
    transform: translate(50%,50%) rotate(45deg);
}
.card:hover {
    transform: translateY(-10px);
    box-shadow:0 25px 60px rgba(0,0,0,0.35);
}
.card h3 {
    font-size:1.4em;
    margin-bottom:10px;
    color:#fff;
}
.desc {
    font-size:0.95em;
    color:#e0e0e0;
    margin-bottom:12px;
    min-height:45px;
}
.price {
    font-size:1.2em;
    font-weight:700;
    color:#ffdf7e;
    margin-bottom:10px;
}
.stock {
    font-size:0.85em;
    margin-bottom:15px;
    color:#ccc;
}

/* Cart actions */
.actions {
    display:flex;
    align-items:center;
    justify-content:space-between;
}
input[type="number"] {
    width:50px;
    padding:5px;
    border-radius:6px;
    border:none;
    text-align:center;
    outline:none;
}

/* Buttons */
.btn {
    padding:8px 18px;
    background: linear-gradient(45deg, #4facfe, #00f2fe, #ffcc33);
    color:#1a1a1a;
    font-weight:600;
    border:none;
    border-radius:50px;
    cursor:pointer;
    transition: all 0.3s ease, transform 0.3s ease, box-shadow 0.3s ease;
}
.btn:hover {
    transform: scale(1.08) translateY(-2px);
    box-shadow: 0 0 15px #4facfe, 0 0 25px #00f2fe, 0 0 35px #ffcc33;
}

/* Total amount card glow */
.total-card {
    background: rgba(255,255,255,0.2);
    backdrop-filter: blur(20px);
    border-radius:25px;
    padding:25px;
    text-align:center;
    box-shadow: 0 0 20px #ffdf7e, 0 0 40px #4facfe, 0 0 60px #00f2fe;
    transition: transform 0.3s, box-shadow 0.3s;
}
.total-card:hover {
    transform: scale(1.05);
    box-shadow: 0 0 30px #ffdf7e, 0 0 60px #4facfe, 0 0 90px #00f2fe;
}

/* Checkout button glow */
.checkout-btn {
    margin-top:15px;
    padding:12px 28px;
    font-size:16px;
    font-weight:600;
    border-radius:50px;
    border:none;
    cursor:pointer;
    color:#1a1a1a;
    background: linear-gradient(45deg, #4facfe, #00f2fe, #ffcc33);
    transition: all 0.3s ease, transform 0.3s ease, box-shadow 0.3s ease;
}
.checkout-btn:hover {
    transform: scale(1.08);
    box-shadow: 0 0 15px #4facfe, 0 0 25px #00f2fe, 0 0 35px #ffcc33;
}

/* Empty cart message */
.empty-cart {
    text-align:center;
    font-size:1.2em;
    margin-top:40px;
    color:#fff;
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

<h2>Your Shopping Cart</h2>

<div class="product-grid">
<%
    double grandTotal = 0.0;
    if(cart.isEmpty()) {
%>
    <p class="empty-cart">Your cart is empty. <a href="products.jsp" style="color:#ffdf7e;">Shop now</a></p>
<%
    } else {
        try(Connection conn = DBConnection.getConnection()) {
            for(Map.Entry<Integer,Integer> entry : cart.entrySet()) {
                int pid = entry.getKey();
                int qty = entry.getValue();
                String sql = "SELECT name, description, price, stock FROM products WHERE id=?";
                try(PreparedStatement ps = conn.prepareStatement(sql)) {
                    ps.setInt(1, pid);
                    try(ResultSet rs = ps.executeQuery()) {
                        if(rs.next()) {
                            String name = rs.getString("name");
                            String desc = rs.getString("description");
                            double price = rs.getDouble("price");
                            int stock = rs.getInt("stock");
                            double total = price * qty;
                            grandTotal += total;
%>
    <div class="card">
        <h3><%=name%></h3>
        <p class="desc"><%=desc%></p>
        <p class="price">₹<%=price%> x <%=qty%> = ₹<%=total%></p>
        <p class="stock">In Stock: <%=stock%></p>
        <form action="cart.jsp" method="get" class="actions">
            <input type="number" name="quantity" value="<%=qty%>" min="1" max="<%=stock%>">
            <input type="hidden" name="productId" value="<%=pid%>">
            <button type="submit" class="btn">Update</button>
            <a href="cart.jsp?remove=<%=pid%>" class="btn">Remove</a>
        </form>
    </div>
<%
                        }
                    }
                }
            }
%>
    <div class="total-card">
        <h3>Total Amount</h3>
        <p class="price">₹ <%=grandTotal%></p>
        <a href="checkout.jsp" class="checkout-btn">Proceed to Checkout</a>
    </div>
<%
        } catch(Exception e) {
            out.println("<p style='color:red; text-align:center;'>Error: "+e.getMessage()+"</p>");
        }
    }
%>
</div>
</body>
</html>
