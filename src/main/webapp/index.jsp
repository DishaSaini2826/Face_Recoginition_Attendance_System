<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String loginError = (String) session.getAttribute("loginError");
    String errorRole = (String) session.getAttribute("errorRole");
    if (loginError != null) {
        session.removeAttribute("loginError");
        session.removeAttribute("errorRole");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MarkMe - AI Attendance System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,400;14..32,600;14..32,700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        body {
            font-family: 'Inter', sans-serif;
            background: #f0f2f5;
        }
        .navbar {
            background: #2c3e50;
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .logo {
            font-size: 1.5rem;
            font-weight: bold;
            color: white;
        }
        .logo i {
            margin-right: 10px;
        }
        .nav-links a {
            color: white;
            text-decoration: none;
            margin-left: 20px;
        }
        .btn-login {
            background: #667eea;
            padding: 8px 20px;
            border-radius: 50px;
            transition: 0.3s;
        }
        .btn-login:hover {
            background: #5a67d8;
        }
        .container {
            max-width: 1200px;
            margin: 2rem auto;
            padding: 0 20px;
        }
        .hero {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 100px 20px;
            text-align: center;
            border-radius: 20px;
            margin-top: 30px;
        }
        .hero h1 { font-size: 3rem; margin-bottom: 20px; }
        .hero p { font-size: 1.2rem; margin-bottom: 30px; }
        .btn-outline-light {
            border: 2px solid white;
            background: transparent;
            color: white;
            padding: 12px 30px;
            border-radius: 50px;
            font-weight: 600;
            transition: 0.3s;
            text-decoration: none;
            display: inline-block;
        }
        .btn-outline-light:hover { background: white; color: #667eea; }
        .features {
            display: flex;
            gap: 30px;
            margin: 60px 0;
            flex-wrap: wrap;
            justify-content: center;
        }
        .feature-card {
            background: white;
            border-radius: 15px;
            padding: 25px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
            transition: transform 0.3s;
            flex: 1;
            min-width: 200px;
        }
        .feature-card:hover { transform: translateY(-5px); }
        .feature-card i { font-size: 3rem; color: #667eea; margin-bottom: 15px; }
        footer {
            text-align: center;
            padding: 30px;
            background: #2c3e50;
            color: white;
            margin-top: 50px;
        }

        /* ---------- Login Modal Styles ---------- */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0,0,0,0.5);
            backdrop-filter: blur(5px);
            z-index: 1000;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: rgba(255,255,255,0.98);
            border-radius: 28px;
            padding: 35px;
            width: 480px;
            max-width: 90%;
            box-shadow: 0 25px 50px -12px rgba(0,0,0,0.25);
            animation: fadeIn 0.3s ease;
        }
        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 10px;
        }
        .modal-header h2 {
            margin: 0;
            font-size: 1.8rem;
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }
        .close-modal {
            font-size: 28px;
            cursor: pointer;
            color: #9ca3af;
            transition: 0.2s;
        }
        .close-modal:hover {
            color: #374151;
        }
        .subtitle {
            color: #6b7280;
            margin-bottom: 25px;
            font-size: 0.9rem;
        }
        .role-tabs {
            display: flex;
            gap: 8px;
            margin-bottom: 30px;
            background: #f3f4f6;
            border-radius: 60px;
            padding: 5px;
        }
        .role-tab {
            flex: 1;
            text-align: center;
            padding: 10px 0;
            cursor: pointer;
            font-weight: 600;
            color: #6b7280;
            border-radius: 40px;
            transition: all 0.3s;
            font-size: 14px;
        }
        .role-tab.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            box-shadow: 0 4px 12px rgba(102,126,234,0.3);
        }
        .login-form {
            display: none;
        }
        .login-form.active {
            display: block;
            animation: fadeIn 0.3s ease;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 600;
            color: #374151;
            font-size: 14px;
        }
        .input-group {
            position: relative;
        }
        .input-group i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #9ca3af;
            font-size: 18px;
            transition: 0.2s;
        }
        .input-group input, .input-group select {
            width: 100%;
            padding: 12px 15px 12px 45px;
            border: 1.5px solid #e5e7eb;
            border-radius: 18px;
            font-size: 15px;
            font-family: 'Inter', sans-serif;
            outline: none;
            transition: 0.2s;
            background: white;
        }
        .input-group select {
            appearance: none;
            cursor: pointer;
            padding-right: 40px;
        }
        .input-group input:focus, .input-group select:focus {
            border-color: #667eea;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
        }
        .input-group input:focus + i, 
        .input-group select:focus + i {
            color: #667eea;
        }
        .toggle-password {
            position: absolute;
            right: 15px;
            left: auto !important;
            cursor: pointer;
            z-index: 2;
        }
        button[type="submit"] {
            width: 100%;
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            padding: 14px;
            border: none;
            border-radius: 40px;
            font-weight: 600;
            font-size: 16px;
            cursor: pointer;
            transition: 0.2s;
            margin-top: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
        }
        button[type="submit"]:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px -5px rgba(102,126,234,0.4);
        }
        .form-error {
            background: #fee2e2;
            color: #dc2626;
            padding: 10px;
            border-radius: 12px;
            font-size: 13px;
            text-align: center;
            margin-top: 15px;
            border-left: 3px solid #dc2626;
            display: none;
        }
        .form-error.show {
            display: block;
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <div class="logo">
            <i class="fas fa-face-smile"></i> MarkMe
        </div>
        <div class="nav-links">
            <a href="index.jsp">Home</a>
            <a href="contact.jsp">Contact</a>
            <a href="#" id="openLoginBtn" class="btn-login">Login <i class="fas fa-arrow-right-to-bracket"></i></a>
        </div>
    </nav>

    <div class="container">
        <div class="hero">
            <h1><i class="fas fa-face-smile"></i> MarkMe</h1>
            <p>Face Recognition Attendance System</p>
            <p>Mark attendance with a smile – fast, secure, and accurate.</p>
            <a href="#" id="heroLoginBtn" class="btn-outline-light">Get Started →</a>
        </div>

        <div class="features">
            <div class="feature-card">
                <i class="fas fa-camera"></i>
                <h3>Face Recognition</h3>
                <p>Advanced AI detects and verifies faces in real time.</p>
            </div>
            <div class="feature-card">
                <i class="fas fa-chart-line"></i>
                <h3>Analytics Dashboard</h3>
                <p>Visualize attendance trends with interactive charts.</p>
            </div>
            <div class="feature-card">
                <i class="fas fa-user-shield"></i>
                <h3>Role-Based Access</h3>
                <p>Student, Teacher, Admin – each with tailored features.</p>
            </div>
        </div>
    </div>

    <footer>
        <p>&copy; 2026 MarkMe. All rights reserved.</p>
    </footer>

    <!-- Login Modal -->
    <div id="loginModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h2><i class="fas fa-face-smile"></i> MarkMe Login</h2>
                <span class="close-modal" id="closeModalBtn">&times;</span>
            </div>
            <div class="subtitle">Sign in to your account</div>
            <div class="role-tabs">
                <div class="role-tab" data-role="student">Student</div>
                <div class="role-tab" data-role="teacher">Teacher</div>
                <div class="role-tab" data-role="admin">Admin</div>
            </div>

            <!-- Student Form -->
            <form action="<%= request.getContextPath() %>/login" method="post" class="login-form" id="studentForm">
                <input type="hidden" name="role" value="student">
                <div class="form-group">
                    <label>Student ID</label>
                    <div class="input-group">
                        <i class="fas fa-id-card"></i>
                        <input type="text" name="id" id="studentId" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Class</label>
                    <div class="input-group">
                        <i class="fas fa-graduation-cap"></i>
                        <select name="class" id="studentClass" required>
                            <option value="" disabled selected>Select Class</option>
                            <option value="BBA">BBA</option>
                            <option value="BCA">BCA</option>
                            <option value="MBA">MBA</option>
                            <option value="MCA">MCA</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <div class="input-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" name="password" id="studentPassword" required>
                        <i class="fas fa-eye-slash toggle-password" data-target="studentPassword"></i>
                    </div>
                </div>
                <button type="submit">Login as Student <i class="fas fa-arrow-right"></i></button>
                <div class="form-error" id="studentError"></div>
            </form>

            <!-- Teacher Form -->
            <form action="<%= request.getContextPath() %>/login" method="post" class="login-form" id="teacherForm">
                <input type="hidden" name="role" value="teacher">
                <div class="form-group">
                    <label>Teacher ID</label>
                    <div class="input-group">
                        <i class="fas fa-chalkboard-user"></i>
                        <input type="text" name="id" id="teacherId" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <div class="input-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" name="password" id="teacherPassword" required>
                        <i class="fas fa-eye-slash toggle-password" data-target="teacherPassword"></i>
                    </div>
                </div>
                <button type="submit">Login as Teacher <i class="fas fa-arrow-right"></i></button>
                <div class="form-error" id="teacherError"></div>
            </form>

            <!-- Admin Form -->
            <form action="<%= request.getContextPath() %>/login" method="post" class="login-form" id="adminForm">
                <input type="hidden" name="role" value="admin">
                <div class="form-group">
                    <label>Admin Username</label>
                    <div class="input-group">
                        <i class="fas fa-user-shield"></i>
                        <input type="text" name="id" id="adminId" required>
                    </div>
                </div>
                <div class="form-group">
                    <label>Password</label>
                    <div class="input-group">
                        <i class="fas fa-lock"></i>
                        <input type="password" name="password" id="adminPassword" required>
                        <i class="fas fa-eye-slash toggle-password" data-target="adminPassword"></i>
                    </div>
                </div>
                <button type="submit">Login as Admin <i class="fas fa-arrow-right"></i></button>
                <div class="form-error" id="adminError"></div>
            </form>
        </div>
    </div>

    <script>
        // DOM elements
        const modal = document.getElementById('loginModal');
        const openBtns = document.querySelectorAll('#openLoginBtn, #heroLoginBtn');
        const closeBtn = document.getElementById('closeModalBtn');
        const tabs = document.querySelectorAll('.role-tab');
        const forms = document.querySelectorAll('.login-form');
        
        // Error elements for each role
        const studentErrorDiv = document.getElementById('studentError');
        const teacherErrorDiv = document.getElementById('teacherError');
        const adminErrorDiv = document.getElementById('adminError');

        // Helper to clear all errors
        function clearAllErrors() {
            studentErrorDiv.innerText = '';
            studentErrorDiv.classList.remove('show');
            teacherErrorDiv.innerText = '';
            teacherErrorDiv.classList.remove('show');
            adminErrorDiv.innerText = '';
            adminErrorDiv.classList.remove('show');
        }

        // Open/close modal
        function openModal() { modal.style.display = 'flex'; }
        function closeModal() { modal.style.display = 'none'; }

        openBtns.forEach(btn => {
            btn.addEventListener('click', (e) => {
                e.preventDefault();
                clearAllErrors(); // fresh start
                openModal();
            });
        });
        closeBtn.addEventListener('click', closeModal);
        window.addEventListener('click', (e) => {
            if (e.target === modal) closeModal();
        });

        // Role tabs switching (also clear errors)
        function activateRole(role) {
            tabs.forEach(tab => {
                const tabRole = tab.getAttribute('data-role');
                if (tabRole === role) tab.classList.add('active');
                else tab.classList.remove('active');
            });
            forms.forEach(form => form.classList.remove('active'));
            document.getElementById(role + 'Form').classList.add('active');
            clearAllErrors();
        }

        tabs.forEach(tab => {
            tab.addEventListener('click', () => {
                const role = tab.getAttribute('data-role');
                activateRole(role);
            });
        });

        // Password visibility toggle
        document.querySelectorAll('.toggle-password').forEach(icon => {
            icon.addEventListener('click', function() {
                const targetId = this.getAttribute('data-target');
                const input = document.getElementById(targetId);
                if (input.type === 'password') {
                    input.type = 'text';
                    this.classList.remove('fa-eye-slash');
                    this.classList.add('fa-eye');
                } else {
                    input.type = 'password';
                    this.classList.remove('fa-eye');
                    this.classList.add('fa-eye-slash');
                }
            });
        });

        // Input event listeners to clear error when user types
        const studentInputs = ['studentId', 'studentClass', 'studentPassword'];
        const teacherInputs = ['teacherId', 'teacherPassword'];
        const adminInputs = ['adminId', 'adminPassword'];

        studentInputs.forEach(id => {
            const el = document.getElementById(id);
            if (el) el.addEventListener('input', () => {
                studentErrorDiv.classList.remove('show');
            });
        });
        teacherInputs.forEach(id => {
            const el = document.getElementById(id);
            if (el) el.addEventListener('input', () => {
                teacherErrorDiv.classList.remove('show');
            });
        });
        adminInputs.forEach(id => {
            const el = document.getElementById(id);
            if (el) el.addEventListener('input', () => {
                adminErrorDiv.classList.remove('show');
            });
        });

        // Client-side validation
        function validateForm(role) {
            let idField, passwordField, classField = null;
            let errorDiv;
            if (role === 'student') {
                idField = document.getElementById('studentId');
                passwordField = document.getElementById('studentPassword');
                classField = document.getElementById('studentClass');
                errorDiv = studentErrorDiv;
                if (!classField.value) {
                    errorDiv.innerText = 'Please select your class.';
                    errorDiv.classList.add('show');
                    classField.focus();
                    return false;
                }
            } else if (role === 'teacher') {
                idField = document.getElementById('teacherId');
                passwordField = document.getElementById('teacherPassword');
                errorDiv = teacherErrorDiv;
            } else {
                idField = document.getElementById('adminId');
                passwordField = document.getElementById('adminPassword');
                errorDiv = adminErrorDiv;
            }
            if (!idField.value.trim()) {
                errorDiv.innerText = 'Please enter your ID.';
                errorDiv.classList.add('show');
                idField.focus();
                return false;
            }
            if (!passwordField.value.trim()) {
                errorDiv.innerText = 'Please enter your password.';
                errorDiv.classList.add('show');
                passwordField.focus();
                return false;
            }
            return true;
        }

        // Attach submit handlers
        document.getElementById('studentForm').addEventListener('submit', function(e) {
            if (!validateForm('student')) e.preventDefault();
        });
        document.getElementById('teacherForm').addEventListener('submit', function(e) {
            if (!validateForm('teacher')) e.preventDefault();
        });
        document.getElementById('adminForm').addEventListener('submit', function(e) {
            if (!validateForm('admin')) e.preventDefault();
        });

        // Show server-side error for the correct role (from session)
        <% if (loginError != null && !loginError.isEmpty() && errorRole != null) { %>
            // Activate the correct role tab first
            activateRole('<%= errorRole %>');
            // Then display error in the corresponding error div
            let errorDiv = null;
            if ('<%= errorRole %>' === 'student') errorDiv = studentErrorDiv;
            else if ('<%= errorRole %>' === 'teacher') errorDiv = teacherErrorDiv;
            else if ('<%= errorRole %>' === 'admin') errorDiv = adminErrorDiv;
            if (errorDiv) {
                errorDiv.innerText = '<%= loginError %>';
                errorDiv.classList.add('show');
            }
            openModal();
        <% } %>
    </script>
</body>
</html>