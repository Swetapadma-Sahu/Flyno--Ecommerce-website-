<%@ page import="java.sql.*" %>
<%@ page import="com.ecommerce.DBConnection" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String email = request.getParameter("email");
    String password = request.getParameter("password");

    if (email != null && password != null) {
        try (Connection conn = DBConnection.getConnection()) {

            // ✅ First check Admins
            String adminSql = "SELECT * FROM admins WHERE email=? AND password=?";
            try (PreparedStatement ps = conn.prepareStatement(adminSql)) {
                ps.setString(1, email);
                ps.setString(2, password);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        session.setAttribute("adminEmail", rs.getString("email"));
                        session.setAttribute("adminName", rs.getString("name"));
                        response.sendRedirect("adminDashboard.jsp");
                        return;
                    }
                }
            }

            // ✅ Otherwise, check Users
            String userSql = "SELECT * FROM users WHERE email=? AND password=?";
            try (PreparedStatement ps = conn.prepareStatement(userSql)) {
                ps.setString(1, email);
                ps.setString(2, password);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        session.setAttribute("userEmail", rs.getString("email"));
                        session.setAttribute("userName", rs.getString("fullname"));
                        response.sendRedirect("index.jsp");
                        return;
                    }
                }
            }

            out.println("<p style='color:red; text-align:center;'>Invalid email or password!</p>");
        } catch (Exception e) {
            out.println("<p style='color:red;'>Error: " + e.getMessage() + "</p>");
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Login - E-Commerce</title>
    <style>
        body {
            margin: 0;
            padding: 0;
            font-family: "Poppins", sans-serif;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background-color: #f5f5f5; /* solid light aesthetic */
        }

        .login-container {
            background: #ffffff;
            padding: 40px;
            border-radius: 14px;
            box-shadow: 0 8px 25px rgba(0, 0, 0, 0.15);
            width: 100%;
            max-width: 380px;
            text-align: center;
            animation: fadeIn 0.8s ease;
        }

        .login-container h2 {
            margin-bottom: 20px;
            color: #333;
            font-size: 26px;
            font-weight: 600;
        }

        .form-group {
            margin-bottom: 18px;
            text-align: left;
        }

        .form-group label {
            display: block;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 6px;
            color: #444;
        }

        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ccc;
            border-radius: 8px;
            font-size: 15px;
            outline: none;
            transition: all 0.3s ease;
        }

        .form-group input:focus {
            border-color: #4a90e2;
            box-shadow: 0 0 6px rgba(74, 144, 226, 0.4);
        }

        .btn {
            width: 100%;
            padding: 12px;
            background: #4a90e2; /* solid primary button */
            border: none;
            color: #fff;
            font-size: 16px;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: background 0.3s ease, transform 0.2s ease;
        }

        .btn:hover {
            background: #357abd;
            transform: translateY(-2px);
        }

        .register-link {
            margin-top: 20px;
            display: block;
            color: #4a90e2;
            text-decoration: none;
            font-weight: 500;
            transition: color 0.3s ease;
        }

        .register-link:hover {
            color: #2c5282;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(30px); }
            to { opacity: 1; transform: translateY(0); }
        }
    </style>
</head>
<body>
    <div class="login-container">
        <h2>Login</h2>
        <form method="post" action="login.jsp">
            <div class="form-group">
                <label>Email</label>
                <input type="email" name="email" required>
            </div>

            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" required>
            </div>

            <button type="submit" class="btn">Login</button>
        </form>
        <a href="register.jsp" class="register-link">New user? Register here</a>
    </div>
</body>
</html>
