<%@ page contentType="text/html;charset=UTF-8" %>
<!DOCTYPE html>
<html>
<head>
    <title>Contact Us - MarkMe</title>
    <link rel="stylesheet" href="css/style.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        body { background: #f0f2f5; font-family: 'Inter', sans-serif; }
        .contact-container { max-width: 800px; margin: 50px auto; background: white; border-radius: 20px; padding: 40px; box-shadow: 0 10px 30px rgba(0,0,0,0.1); }
        .contact-info { display: flex; justify-content: space-between; margin-bottom: 30px; flex-wrap: wrap; gap: 20px; }
        .info-card { background: #f8f9fa; padding: 20px; border-radius: 15px; flex: 1; text-align: center; }
        .info-card i { font-size: 2rem; color: #667eea; margin-bottom: 10px; }
        .form-group { margin-bottom: 20px; }
        label { font-weight: 600; display: block; margin-bottom: 8px; }
        input, textarea, select { width: 100%; padding: 12px; border: 1px solid #ddd; border-radius: 8px; }
        button { background: #667eea; color: white; padding: 12px 30px; border: none; border-radius: 8px; cursor: pointer; }
        .alert { background: #d4edda; color: #155724; padding: 10px; border-radius: 8px; margin-bottom: 20px; }
    </style>
</head>
<body>
    <nav class="navbar">
        <div class="logo"><i class="fas fa-face-smile"></i> MarkMe</div>
        <div class="nav-links">
            <a href="index.jsp">Home</a>
            <a href="contact.jsp">Contact</a>
            <a href="index.jsp">Login</a>
        </div>
    </nav>
    <div class="contact-container">
        <h2><i class="fas fa-envelope"></i> Get in Touch</h2>
        <div class="contact-info">
            <div class="info-card"><i class="fas fa-phone-alt"></i><h4>Call Us</h4><p>+1 800 123 4567</p></div>
            <div class="info-card"><i class="fas fa-envelope"></i><h4>Email</h4><p>support@markme.com</p></div>
            <div class="info-card"><i class="fas fa-map-marker-alt"></i><h4>Visit</h4><p>123 AI Street, Tech City</p></div>
        </div>
        <% if(request.getAttribute("success") != null) { %>
            <div class="alert"><%= request.getAttribute("success") %></div>
        <% } %>
        <form action="contact" method="post">
            <div class="form-group"><label>Student ID (optional)</label><input type="text" name="studentId"></div>
            <div class="form-group"><label>Full Name *</label><input type="text" name="name" required></div>
            <div class="form-group"><label>Class</label><select name="class"><option>Select Class</option><option>BBA</option><option>BCA</option><option>MBA</option><option>MCA</option></select></div>
            <div class="form-group"><label>Email *</label><input type="email" name="email" required></div>
            <div class="form-group"><label>Message *</label><textarea name="message" rows="5" required></textarea></div>
            <button type="submit">Send Message</button>
        </form>
    </div>
</body>
</html>