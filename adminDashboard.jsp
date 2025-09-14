<%
    String adminEmail = (String) session.getAttribute("adminEmail");
    if (adminEmail == null) {
        response.sendRedirect("adminLogin.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard</title>
    <!-- Font Awesome for icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        /* Full height layout */
        html, body {
            height: 100%;
            margin: 0;
            padding: 0;
            display: flex;
            flex-direction: column;
            font-family: 'Segoe UI', Tahoma, sans-serif;
            background: linear-gradient(135deg, #e6f0ff, #f9fbff);
            color: #2c3e50;
        }

        /* Navbar */
        .navbar {
            background: #34495e;
            padding: 15px;
            text-align: center;
        }
        .navbar a {
            color: #ecf0f1;
            margin: 0 20px;
            text-decoration: none;
            font-weight: 600;
            transition: color 0.3s ease;
        }
        .navbar a:hover { color: #f1c40f; }

        /* Main container */
        .container {
            flex: 1; /* takes remaining space to push footer down */
            padding: 50px 20px;
            text-align: center;
        }

        h1 {
            font-size: 2.2em;
            margin-bottom: 15px;
            color: #34495e;
        }
        p {
            font-size: 1.1em;
            color: #555;
        }

        /* Card grid */
        .cards {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
            gap: 25px;
            margin-top: 40px;
        }
        .card {
            background: rgba(255,255,255,0.8);
            backdrop-filter: blur(8px);
            border-radius: 15px;
            padding: 30px;
            box-shadow: 0 6px 15px rgba(0,0,0,0.15);
            transition: transform 0.3s ease, box-shadow 0.3s ease;
        }
        .card:hover {
            transform: translateY(-8px);
            box-shadow: 0 12px 25px rgba(0,0,0,0.25);
        }
        .card h3 {
            margin-bottom: 10px;
            color: #34495e;
        }
        .card a {
            display: inline-block;
            margin-top: 10px;
            color: #2980b9;
            font-weight: bold;
            text-decoration: none;
            transition: 0.3s;
        }
        .card a:hover {
            text-decoration: underline;
        }

        /* Footer */
        footer {
            background: #2c3e50;
            color: #ecf0f1;
            text-align: center;
            padding: 12px 0;
            font-size: 0.9em;
        }

        /* Responsive */
        @media(max-width:768px){
            .container { padding: 30px 15px; }
            h1 { font-size: 1.8em; }
            .card { padding: 25px; }
            .navbar a { margin: 0 12px; font-size: 14px; }
        }
    </style>
</head>
<body>
    <!-- Navbar -->
    <div class="navbar">
        <a href="adminDashboard.jsp"><i class="fas fa-home"></i> Dashboard</a>
        <a href="manageProducts.jsp"><i class="fas fa-box"></i> Products</a>
        <a href="manageOrders.jsp"><i class="fas fa-shopping-cart"></i> Orders</a>
        <a href="manageUsers.jsp"><i class="fas fa-users"></i> Users</a>
        <a href="adminLogout.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
    </div>

    <!-- Main content -->
    <div class="container">
        <h1>Welcome, Admin</h1>
        <p>Select a section to manage the store:</p>

        <div class="cards">
            <div class="card">
                <h3><i class="fas fa-box"></i> Manage Products</h3>
                <p>Add, update, or delete products.</p>
                <a href="manageProducts.jsp">Go &rarr;</a>
            </div>
            <div class="card">
                <h3><i class="fas fa-shopping-cart"></i> Manage Orders</h3>
                <p>View and update customer orders.</p>
                <a href="manageOrders.jsp">Go &rarr;</a>
            </div>
            <div class="card">
                <h3><i class="fas fa-users"></i> Manage Users</h3>
                <p>View registered users.</p>
                <a href="manageUsers.jsp">Go &rarr;</a>
            </div>
            <div class="card">
                <h3><i class="fas fa-chart-line"></i> Reports</h3>
                <p>Sales & top product reports.</p>
                <a href="reports.jsp">Go &rarr;</a>
            </div>
        </div>
    </div>

    <!-- Footer -->
    <footer>
        © 2025 Admin Dashboard | E-Commerce System
    </footer>
</body>
</html>
