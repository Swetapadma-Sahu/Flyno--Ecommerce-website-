<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%
    String email = request.getParameter("email");
    String password = request.getParameter("password");

    try (Connection conn = DBConnection.getConnection()) {
        String sql = "SELECT * FROM admins WHERE email=? AND password=?";
        PreparedStatement ps = conn.prepareStatement(sql);
        ps.setString(1, email);
        ps.setString(2, password);
        ResultSet rs = ps.executeQuery();

        if(rs.next()){
            session.setAttribute("adminEmail", email);
            response.sendRedirect("adminDashboard.jsp");
        } else {
            out.println("<p style='color:red;text-align:center;'>Invalid login. <a href='adminLogin.jsp'>Try again</a></p>");
        }
    } catch(Exception e){
        out.println("Error: " + e.getMessage());
    }
%>
