<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    String name = request.getParameter("name");
    double price = Double.parseDouble(request.getParameter("price"));
    String description = request.getParameter("description");

    try(Connection conn = DBConnection.getConnection()){
        String sql = "INSERT INTO products(name, price, description) VALUES(?,?,?)";
        try(PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setString(1, name);
            ps.setDouble(2, price);
            ps.setString(3, description);
            ps.executeUpdate();
        }
        response.sendRedirect("manageProducts.jsp");
    }catch(Exception e){
        out.println("<p style='color:red;'>Error: "+e.getMessage()+"</p>");
    }
%>
