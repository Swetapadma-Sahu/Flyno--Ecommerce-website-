<%
    // Invalidate the session and log out
    session.invalidate();

    // Redirect to admin login page
    response.sendRedirect("login.jsp");
%>
