<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    String userEmail = (String) session.getAttribute("userEmail");
    if (userEmail == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>Fynlo - Home</title>

<!-- Google Fonts + Icons -->
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@400;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<style>
* { margin:0; padding:0; box-sizing:border-box; font-family:'Poppins',sans-serif; }

body {
    min-height:100vh;
    display:flex;
    flex-direction:column;
    align-items:center;
    background: radial-gradient(circle at top left, #1e3c72, #2a5298);
    color:#fff;
    overflow-x:hidden;
    position:relative;
}

/* Particle canvas behind content */
#particle-canvas {
    position: fixed;
    top:0; left:0;
    width:100%;
    height:100%;
    z-index:-1;
}

/* Navbar */
.navbar {
    width:95%;
    margin:20px auto;
    padding:15px 30px;
    display:flex;
    justify-content:center;
    gap:25px;
    background: rgba(255,255,255,0.15);
    backdrop-filter: blur(12px);
    border-radius:25px;
    box-shadow:0 12px 30px rgba(0,0,0,0.15);
    transition: all 0.4s ease;
}
.navbar a {
    color:#fff;
    text-decoration:none;
    font-weight:600;
    padding:10px 25px;
    border-radius:15px;
    display:flex;
    align-items:center;
    gap:8px;
    transition: all 0.3s ease, transform 0.3s ease;
}
.navbar a:hover {
    background: rgba(255,255,255,0.25);
    color:#ffdf7e;
    transform: scale(1.1) rotate(-3deg);
}
.navbar a i { transition: transform 0.3s ease; }
.navbar a:hover i { transform: translateY(-5px) rotate(20deg); }

/* Welcome Card */
.welcome-card {
    margin-top:60px;
    width:90%;
    max-width:800px;
    background: linear-gradient(135deg, rgba(255,255,255,0.1), rgba(255,255,255,0.05));
    backdrop-filter: blur(20px);
    border-radius:35px;
    padding:60px 50px;
    text-align:center;
    box-shadow:0 25px 60px rgba(0,0,0,0.1);
    animation: floatCard 5s ease-in-out infinite;
}
@keyframes floatCard {
    0%{ transform:translateY(0); }
    50%{ transform:translateY(-20px); }
    100%{ transform:translateY(0); }
}
.welcome-card h1 {
    font-size:3em;
    font-weight:700;
    background: linear-gradient(90deg, #4facfe, #00f2fe, #ffcc33);
    -webkit-background-clip: text;
    -webkit-text-fill-color: transparent;
    margin-bottom:20px;
    letter-spacing:1px;
}
.welcome-card p {
    font-size:1.25em;
    color:#e0e0e0;
    margin-bottom:30px;
    line-height:1.5;
}

/* CTA Button */
.cta-btn {
    display:inline-block;
    padding:18px 50px;
    border-radius:50px;
    background: linear-gradient(45deg, #4facfe, #00f2fe, #ffcc33);
    background-size: 300% 300%;
    color:#1a1a1a;
    font-weight:700;
    font-size:1.2em;
    text-decoration:none;
    transition: all 0.4s ease;
    box-shadow:0 12px 25px rgba(0,0,0,0.2);
}
.cta-btn:hover {
    animation: glowing 2s linear infinite;
    transform: translateY(-5px) scale(1.05);
    box-shadow:0 18px 35px rgba(0,0,0,0.25);
}
@keyframes glowing {
    0%{background-position:0% 50%;}
    50%{background-position:100% 50%;}
    100%{background-position:0% 50%;}
}

/* Footer */
footer {
    margin-top:auto;
    width:100%;
    background: rgba(255,255,255,0.15);
    backdrop-filter: blur(12px);
    padding:25px 0;
    text-align:center;
    color:#fff;
    font-weight:500;
    box-shadow:0 -5px 20px rgba(0,0,0,0.1);
    position:relative;
    overflow:hidden;
}
footer::before {
    content:"";
    position:absolute;
    top:0; left:0; width:100%; height:100%;
    background: linear-gradient(120deg, #4facfe, #00f2fe, #ffcc33, #4facfe);
    background-size: 300% 300%;
    animation: gradientMove 8s ease infinite;
    z-index:-1;
    opacity:0.2;
    border-radius:0 0 30px 30px;
}
@keyframes gradientMove {
    0% { background-position:0% 50%; }
    50% { background-position:100% 50%; }
    100% { background-position:0% 50%; }
}

/* Responsive */
@media(max-width:768px){
    .welcome-card { padding:40px 25px; }
    .welcome-card h1 { font-size:2.2em; }
    .welcome-card p { font-size:1em; }
    .navbar { flex-wrap:wrap; gap:15px; }
}
</style>
</head>
<body>
<canvas id="particle-canvas"></canvas>

<!-- Navbar -->
<div class="navbar">
    <a href="index.jsp"><i class="fas fa-home"></i> Home</a>
    <a href="products.jsp"><i class="fas fa-box"></i> Products</a>
    <a href="cart.jsp"><i class="fas fa-shopping-cart"></i> Cart</a>
    <a href="myOrders.jsp"><i class="fas fa-receipt"></i> My Orders</a>
    <a href="logout.jsp"><i class="fas fa-sign-out-alt"></i> Logout</a>
</div>

<!-- Welcome Card -->
<div class="welcome-card">
    <h1>Welcome to Fynlo 👋</h1>
    <p>Discover a vibrant collection of products with smooth, effortless shopping. Fynlo transforms every purchase into a delightful experience.</p>
    <a href="products.jsp" class="cta-btn">Start Shopping</a>
</div>

<!-- Footer -->
<footer>
    &copy; 2025 Fynlo. All Rights Reserved.
</footer>

<script>
// Particle Animation
const canvas = document.getElementById('particle-canvas');
const ctx = canvas.getContext('2d');
canvas.width = window.innerWidth;
canvas.height = window.innerHeight;

let particlesArray = [];
const colors = ['#4facfe', '#00f2fe', '#ffcc33', '#ffffff'];

window.addEventListener('resize', function(){
    canvas.width = window.innerWidth;
    canvas.height = window.innerHeight;
});

class Particle {
    constructor(){
        this.x = Math.random()*canvas.width;
        this.y = Math.random()*canvas.height;
        this.size = Math.random()*3+1;
        this.speedX = Math.random()*1.5-0.75;
        this.speedY = Math.random()*1.5-0.75;
        this.color = colors[Math.floor(Math.random()*colors.length)];
    }
    update(){
        this.x += this.speedX;
        this.y += this.speedY;
        if(this.x <0 || this.x>canvas.width) this.speedX*=-1;
        if(this.y <0 || this.y>canvas.height) this.speedY*=-1;
    }
    draw(){
        ctx.fillStyle = this.color;
        ctx.beginPath();
        ctx.arc(this.x,this.y,this.size,0,Math.PI*2);
        ctx.fill();
    }
}

function init(){
    particlesArray = [];
    for(let i=0;i<100;i++){
        particlesArray.push(new Particle());
    }
}
function animate(){
    ctx.clearRect(0,0,canvas.width,canvas.height);
    for(let i=0;i<particlesArray.length;i++){
        particlesArray[i].update();
        particlesArray[i].draw();
    }
    requestAnimationFrame(animate);
}
init();
animate();
</script>
</body>
</html>
