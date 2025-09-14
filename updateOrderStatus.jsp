<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    String adminEmail = (String) session.getAttribute("adminEmail");
    if(adminEmail == null){
        response.sendRedirect("adminLogin.jsp");
        return;
    }

    int orderId = Integer.parseInt(request.getParameter("orderId"));
    String status = request.getParameter("status");

    try(Connection conn = DBConnection.getConnection()){
        String sql = "UPDATE orders SET status=? WHERE id=?";
        try(PreparedStatement ps = conn.prepareStatement(sql)){
            ps.setString(1, status);
            ps.setInt(2, orderId);
            ps.executeUpdate();
        }
        response.sendRedirect("manageOrders.jsp");
    }catch(Exception e){
        out.println("<p style='color:red;'>Error: "+e.getMessage()+"</p>");
    }
%>
