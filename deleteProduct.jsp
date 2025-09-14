<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    int id = Integer.parseInt(request.getParameter("id"));

    try(Connection conn = DBConnection.getConnection()){
        String sql = "DELETE FROM products WHERE id=?";
        try(PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        response.sendRedirect("manageProducts.jsp");
    }catch(Exception e){
        out.println("<p style='color:red;'>Error: "+e.getMessage()+"</p>");
    }
%>
