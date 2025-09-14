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
    <title>Manage Products</title>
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

        /* Product Cards Grid */
        .product-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
            gap: 20px;
            max-width: 1200px;
            margin: auto;
        }

        .product-card {
            background: linear-gradient(145deg, #ffffff, #f0f4ff);
            border-radius: 15px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.08);
            padding: 20px;
            transition: transform 0.3s ease, box-shadow 0.3s ease;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .product-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.15);
        }

        .product-card h3 {
            margin: 0 0 10px 0;
            color: #2980b9;
            font-size: 1.2em;
        }

        .product-card p {
            margin: 5px 0;
            font-size: 0.95em;
            color: #555;
        }

        .actions {
            margin-top: 10px;
            display: flex;
            justify-content: space-between;
        }

        .actions button {
            padding: 8px 14px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: bold;
            transition: 0.3s;
        }

        .edit-btn {
            background: #f1c40f; color: #fff;
        }
        .edit-btn:hover {
            background: #e67e22;
        }
        .delete-btn {
            background: #e74c3c; color: #fff;
        }
        .delete-btn:hover {
            background: #c0392b;
        }

        /* Add Product Form */
        .add-form {
            background: linear-gradient(145deg, #ffffff, #f0f4ff);
            padding: 25px 20px;
            border-radius: 15px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.08);
            max-width: 600px;
            margin: 40px auto;
            transition: box-shadow 0.3s ease;
        }

        .add-form h3 {
            text-align: center;
            color: #2980b9;
            margin-bottom: 20px;
        }

        .add-form input, .add-form textarea {
            width: 100%;
            padding: 12px;
            margin: 8px 0;
            border-radius: 8px;
            border: 1px solid #ccc;
            font-size: 1em;
            transition: border-color 0.3s ease;
        }

        .add-form input:focus, .add-form textarea:focus {
            outline: none;
            border-color: #2980b9;
            box-shadow: 0 0 5px rgba(41,128,185,0.3);
        }

        .add-form button {
            width: 100%;
            background: #2980b9;
            color: #fff;
            padding: 12px;
            border: none;
            border-radius: 10px;
            font-weight: bold;
            cursor: pointer;
            transition: 0.3s;
            margin-top: 10px;
        }

        .add-form button:hover {
            background: #1a5276;
        }

        @media(max-width: 768px){
            .product-grid {
                grid-template-columns: 1fr;
            }
            .add-form { padding: 20px 15px; }
        }
    </style>
</head>
<body>
    <h2>Manage Products</h2>

    <div class="product-grid">
        <%
            try(Connection conn = DBConnection.getConnection()){
                String sql = "SELECT * FROM products";
                try(PreparedStatement ps = conn.prepareStatement(sql);
                    ResultSet rs = ps.executeQuery()){
                    while(rs.next()){
                        int pid = rs.getInt("id");
                        String pname = rs.getString("name");
                        double price = rs.getDouble("price");
                        String desc = rs.getString("description");
        %>
        <div class="product-card">
            <h3><%= pname %></h3>
            <p><b>Price:</b> ?<%= price %></p>
            <p><b>Description:</b> <%= desc %></p>
            <div class="actions">
                <form action="editProduct.jsp" method="get" style="display:inline;">
                    <input type="hidden" name="id" value="<%= pid %>">
                    <button type="submit" class="edit-btn">Edit</button>
                </form>
                <form action="deleteProduct.jsp" method="post" style="display:inline;">
                    <input type="hidden" name="id" value="<%= pid %>">
                    <button type="submit" class="delete-btn" onclick="return confirm('Delete this product?');">Delete</button>
                </form>
            </div>
        </div>
        <%
                    }
                }
            }catch(Exception e){
                out.println("<p style='color:red; text-align:center;'>Error: "+e.getMessage()+"</p>");
            }
        %>
    </div>

    <!-- Add Product Form -->
    <div class="add-form">
        <h3>Add New Product</h3>
        <form action="addProduct.jsp" method="post">
            <input type="text" name="name" placeholder="Product Name" required>
            <input type="number" name="price" step="0.01" placeholder="Price" required>
            <textarea name="description" placeholder="Description" rows="3" required></textarea>
            <button type="submit">Add Product</button>
        </form>
    </div>
</body>
</html>
