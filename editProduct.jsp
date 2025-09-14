<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));
    String action = request.getParameter("action");
    if("update".equals(action)){
        String name = request.getParameter("name");
        double price = Double.parseDouble(request.getParameter("price"));
        String description = request.getParameter("description");

        try(Connection conn = DBConnection.getConnection()){
            String sql = "UPDATE products SET name=?, price=?, description=? WHERE id=?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setString(1, name);
                ps.setDouble(2, price);
                ps.setString(3, description);
                ps.setInt(4, id);
                ps.executeUpdate();
            }
            response.sendRedirect("manageProducts.jsp");
        }catch(Exception e){
            out.println("<p style='color:red;'>Error: "+e.getMessage()+"</p>");
        }
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Edit Product</title>
</head>
<body>
    <h2>Edit Product</h2>
    <%
        try(Connection conn = DBConnection.getConnection()){
            String sql = "SELECT * FROM products WHERE id=?";
            try(PreparedStatement ps = conn.prepareStatement(sql)){
                ps.setInt(1, id);
                try(ResultSet rs = ps.executeQuery()){
                    if(rs.next()){
    %>
    <form action="editProduct.jsp" method="post">
        <input type="hidden" name="id" value="<%= id %>">
        <input type="hidden" name="action" value="update">
        Name: <input type="text" name="name" value="<%= rs.getString("name") %>" required><br><br>
        Price: <input type="number" step="0.01" name="price" value="<%= rs.getDouble("price") %>" required><br><br>
        Description: <textarea name="description" required><%= rs.getString("description") %></textarea><br><br>
        <button type="submit">Update</button>
    </form>
    <%
                    }
                }
            }
        }
    %>
</body>
</html>
