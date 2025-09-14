<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    String action = request.getParameter("action");

    try (Connection conn = DBConnection.getConnection()) {
        if("add".equals(action)){
            String name = request.getParameter("name");
            double price = Double.parseDouble(request.getParameter("price"));
            int stock = Integer.parseInt(request.getParameter("stock"));

            PreparedStatement ps = conn.prepareStatement("INSERT INTO products(name, price, stock) VALUES(?,?,?)");
            ps.setString(1, name);
            ps.setDouble(2, price);
            ps.setInt(3, stock);
            ps.executeUpdate();
        }
        else if("delete".equals(action)){
            int id = Integer.parseInt(request.getParameter("id"));
            PreparedStatement ps = conn.prepareStatement("DELETE FROM products WHERE id=?");
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    } catch(Exception e){
        out.println("Error: " + e.getMessage());
    }
    response.sendRedirect("manageProducts.jsp");
%>
