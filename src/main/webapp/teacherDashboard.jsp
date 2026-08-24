<%@ page import="com.attendance.dao.TeacherDAO, com.attendance.model.Teacher, com.attendance.dao.StudentDAO, com.attendance.model.Student, java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("teacher")) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    String teacherId = (String) session.getAttribute("teacherId");
    TeacherDAO tdao = new TeacherDAO();
    Teacher teacher = tdao.getTeacherById(teacherId);
    StudentDAO sdao = new StudentDAO();
    String[] subjects = {"Python", "Data Science", "Java"};
    String[] classes = {"BBA", "BCA", "MBA", "MCA"};
%>
<!DOCTYPE html>
<html>
<head>
    <title>Teacher Dashboard - MarkMe</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,300;14..32,400;14..32,600;14..32,700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }

        .dashboard-container {
            display: flex;
            min-height: 100vh;
        }

        /* Sidebar Glassmorphism */
        .sidebar {
            width: 280px;
            background: rgba(44, 62, 80, 0.9);
            backdrop-filter: blur(12px);
            color: white;
            position: fixed;
            height: 100%;
            overflow-y: auto;
            transition: all 0.3s;
            box-shadow: 4px 0 20px rgba(0,0,0,0.1);
            border-right: 1px solid rgba(255,255,255,0.1);
        }

        .sidebar .logo {
            font-size: 1.8rem;
            font-weight: 700;
            padding: 30px 20px;
            text-align: center;
            border-bottom: 1px solid rgba(255,255,255,0.15);
            margin-bottom: 20px;
        }

        .sidebar .logo i {
            margin-right: 10px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }

        .sidebar nav a {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 14px 24px;
            margin: 6px 16px;
            border-radius: 14px;
            color: #e2e8f0;
            text-decoration: none;
            transition: all 0.3s;
            font-weight: 500;
        }

        .sidebar nav a i {
            width: 24px;
            font-size: 1.2rem;
        }

        .sidebar nav a:hover, .sidebar nav a.active {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            transform: translateX(5px);
            box-shadow: 0 4px 12px rgba(102,126,234,0.3);
        }

        .main-content {
            margin-left: 280px;
            flex: 1;
            padding: 30px;
        }

        .welcome-card {
            background: rgba(255,255,255,0.95);
            border-radius: 24px;
            padding: 20px 30px;
            margin-bottom: 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 15px;
            box-shadow: 0 8px 20px rgba(0,0,0,0.08);
            backdrop-filter: blur(4px);
        }

        .welcome-card h2 {
            font-size: 1.6rem;
            font-weight: 600;
            background: linear-gradient(135deg, #667eea, #764ba2);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }

        .date-badge {
            background: linear-gradient(135deg, #667eea, #764ba2);
            padding: 8px 20px;
            border-radius: 40px;
            color: white;
            font-weight: 600;
            font-size: 0.9rem;
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
            gap: 24px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            border-radius: 24px;
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 18px;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
            transition: transform 0.3s, box-shadow 0.3s;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 15px 30px rgba(0,0,0,0.12);
        }

        .stat-icon {
            width: 60px;
            height: 60px;
            background: linear-gradient(135deg, #667eea, #764ba2);
            border-radius: 18px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 28px;
            color: white;
        }

        .stat-info h3 {
            font-size: 2rem;
            font-weight: 700;
            color: #1e293b;
        }

        .stat-info p {
            color: #64748b;
            font-weight: 500;
        }

        .section {
            display: none;
        }
        .section.active {
            display: block;
            animation: fadeIn 0.4s ease;
        }

        @keyframes fadeIn {
            from { opacity: 0; transform: translateY(10px); }
            to { opacity: 1; transform: translateY(0); }
        }

        .card {
            background: white;
            border-radius: 28px;
            padding: 28px;
            box-shadow: 0 10px 25px -5px rgba(0,0,0,0.1);
            transition: all 0.3s;
        }

        .card h2, .card h3 {
            font-size: 1.5rem;
            font-weight: 700;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 3px solid #667eea;
            display: inline-block;
        }

        .card p {
            margin: 12px 0;
            font-size: 1rem;
            color: #334155;
        }

        .card p strong {
            color: #1e293b;
            width: 120px;
            display: inline-block;
        }

        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            font-weight: 600;
            display: block;
            margin-bottom: 8px;
            color: #1e293b;
        }
        input, select, textarea {
            width: 100%;
            padding: 12px 15px;
            border: 1.5px solid #e5e7eb;
            border-radius: 18px;
            font-size: 0.95rem;
            font-family: 'Inter', sans-serif;
            transition: 0.2s;
        }
        input:focus, select:focus, textarea:focus {
            border-color: #667eea;
            outline: none;
            box-shadow: 0 0 0 3px rgba(102,126,234,0.1);
        }
        .btn {
            background: linear-gradient(135deg, #667eea, #764ba2);
            color: white;
            border: none;
            padding: 12px 28px;
            border-radius: 40px;
            font-weight: 600;
            font-size: 1rem;
            cursor: pointer;
            transition: 0.3s;
        }
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 20px rgba(102,126,234,0.4);
        }
        .btn-danger {
            background: #ef4444;
        }
        .btn-success {
            background: #10b981;
        }

        .filter-row {
            display: flex;
            gap: 20px;
            align-items: flex-end;
            flex-wrap: wrap;
            margin-bottom: 20px;
        }
        .filter-row .form-group {
            flex: 1;
            margin-bottom: 0;
        }
        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }
        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #e2e8f0;
        }
        th {
            background: #f8fafc;
            font-weight: 600;
            color: #1e293b;
        }
        .alert {
            padding: 12px;
            border-radius: 16px;
            margin-bottom: 20px;
        }
        .alert-success { background: #d1fae5; color: #065f46; border-left: 4px solid #10b981; }
        .alert-error { background: #fee2e2; color: #991b1b; border-left: 4px solid #ef4444; }

        @media (max-width: 768px) {
            .sidebar {
                width: 80px;
            }
            .sidebar .logo span, .sidebar nav a span {
                display: none;
            }
            .sidebar nav a i {
                margin: 0;
            }
            .main-content {
                margin-left: 80px;
            }
        }
        .btn-delete {
    background: linear-gradient(135deg, #ef4444, #dc2626);
    color: white;
    border: none;
    padding: 6px 14px;
    border-radius: 30px;
    font-size: 0.8rem;
    font-weight: 600;
    cursor: pointer;
    transition: 0.2s;
    display: inline-flex;
    align-items: center;
    gap: 6px;
}
.btn-delete:hover {
    transform: translateY(-2px);
    box-shadow: 0 4px 10px rgba(239,68,68,0.4);
}
    </style>
</head>
<body>
<div class="dashboard-container">
    <div class="sidebar">
        <div class="logo"><i class="fas fa-face-smile"></i> <span>MarkMe Teacher</span></div>
        <nav>
            <a href="#" class="active" data-section="profile"><i class="fas fa-user"></i> <span>My Profile</span></a>
            <a href="#" data-section="addStudent"><i class="fas fa-user-plus"></i> <span>Add Student</span></a>
            <a href="#" data-section="viewStudents"><i class="fas fa-users"></i> <span>View Students</span></a>
            <a href="#" data-section="viewAttendance"><i class="fas fa-calendar-check"></i> <span>View Attendance</span></a>
            <a href="logout"><i class="fas fa-sign-out-alt"></i> <span>Logout</span></a>
        </nav>
    </div>

    <div class="main-content">
        <!-- Welcome Header -->
        <div class="welcome-card">
            <h2><i class="fas fa-chalkboard-user"></i> Welcome, <%= teacher.getName() %>!</h2>
            <div class="date-badge">
                <i class="fas fa-calendar-alt"></i> <%= new java.text.SimpleDateFormat("EEEE, MMM d, yyyy").format(new java.util.Date()) %>
            </div>
        </div>

        <!-- Stats Cards (optional) -->
        <div class="stats-grid">
    <div class="stat-card">
        <div class="stat-icon"><i class="fas fa-users"></i></div>
        <div class="stat-info">
            <h3 id="totalStudentsCount"><%= sdao.getStudentsByClass(teacher.getAssignedClass()).size() %></h3>
            <p>Total Students</p>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon"><i class="fas fa-chalkboard"></i></div>
        <div class="stat-info">
            <h3><%= teacher.getAssignedClass() + (teacher.getAssignedSemester() != null ? "-" + teacher.getAssignedSemester() : "") %></h3>
            <p>Class</p>
        </div>
    </div>
    <div class="stat-card">
        <div class="stat-icon"><i class="fas fa-book"></i></div>
        <div class="stat-info">
            <h3><%= teacher.getSubjectTaught() %></h3>
            <p>Subject</p>
        </div>
    </div>
</div>

        <div id="alertMsg"></div>

        <!-- Profile Section -->
        <div id="profile-section" class="section active">
            <div class="card">
                <h2><i class="fas fa-user-circle"></i> Teacher Details</h2>
                <p><strong>ID:</strong> <%= teacher.getTeacherId() %></p>
                <p><strong>Name:</strong> <%= teacher.getName() %></p>
                <p><strong>Email:</strong> <%= teacher.getEmail() %></p>
                <p><strong>Subject Taught:</strong> <%= teacher.getSubjectTaught() %></p>
               <p><strong>Class:</strong> <%= teacher.getAssignedClass() + "-" + (teacher.getAssignedSemester() != null ? teacher.getAssignedSemester() : "Not assigned") %></p>
            </div>
        </div>

        <!-- Add Student Section -->
        <div id="addStudent-section" class="section" style="display:none;">
            <div class="card">
                <h3><i class="fas fa-user-plus"></i> Add New Student</h3>
                <% if(request.getAttribute("message") != null) { %>
                    <div class="alert alert-success"><%= request.getAttribute("message") %></div>
                <% } else if(request.getAttribute("error") != null) { %>
                    <div class="alert alert-error"><%= request.getAttribute("error") %></div>
                <% } %>
                <form action="<%= request.getContextPath() %>/teacher/student?action=add" method="post" enctype="multipart/form-data">
                    <div class="form-group"><label>Student ID *</label><input type="text" name="studentId" required></div>
                    <div class="form-group"><label>Full Name *</label><input type="text" name="name" required></div>
                    <div class="form-group"><label>Email *</label><input type="email" name="email" required></div>
                    <div class="form-group">
    <label>Class *</label>
    <select name="class" id="studentClassSelect" onchange="updateStudentSemesterOptions()" required>
        <option value="">Select</option>
        <% for(String cls : classes) { %>
            <option value="<%= cls %>"><%= cls %></option>
        <% } %>
    </select>
</div>
<div class="form-group">
    <label>Semester</label>
    <select name="semester" id="studentSemesterSelect" required>
        <option value="">Select Semester</option>
    </select>
</div>
                    <div class="form-group"><label>Password *</label><input type="password" name="password" required></div>
                    <div class="form-group"><label>Upload Face Image (JPEG) *</label><input type="file" name="image" accept="image/jpeg" required></div>
                    <button type="submit" class="btn">Add Student</button>
                </form>
            </div>
        </div>

       <!-- View Students Section -->
<div id="viewStudents-section" class="section" style="display:none;">
    <div class="card">
        <h3><i class="fas fa-users"></i> All Students</h3>
        <div class="filter-row">
            <div class="form-group">
                <label>Search by Name/ID</label>
                <input type="text" id="studentSearch" placeholder="Enter name or ID..." onkeyup="loadStudentsTable()">
            </div>
        </div>
        <div id="studentsTableContainer">Loading...</div>
    </div>
</div>

<!-- View Attendance Section -->
<div id="viewAttendance-section" class="section" style="display:none;">
    <div class="card">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h3><i class="fas fa-calendar-check"></i> View Attendance</h3>
            <button class="btn" onclick="exportAttendanceCSV()"><i class="fas fa-file-excel"></i> Export to CSV</button>
        </div>
        <div class="filter-row">
            <div class="form-group">
                <label>Date</label>
                <input type="date" id="attDateFilter" onchange="loadAttendanceTable()">
            </div>
            <div class="form-group">
                <label>Search by Name/ID</label>
                <input type="text" id="attSearch" placeholder="Enter name or ID..." onkeyup="loadAttendanceTable()">
            </div>
        </div>
        <div id="attendanceTableContainer">Select filters to view attendance.</div>
    </div>
</div>
    </div>
</div>

<script>
    // Section switching
    function showSection(sectionId, clickedElement) {
        document.querySelectorAll('.section').forEach(s => s.style.display = 'none');
        document.getElementById(sectionId + '-section').style.display = 'block';
        document.querySelectorAll('.sidebar nav a').forEach(a => a.classList.remove('active'));
        if (clickedElement) clickedElement.classList.add('active');
        if (sectionId === 'viewStudents') loadStudentsTable();
        if (sectionId === 'viewAttendance') loadAttendanceTable();
    }

    document.querySelectorAll('.sidebar nav a').forEach(link => {
        link.addEventListener('click', function(e) {
            const section = this.getAttribute('data-section');
            if (section) {
                e.preventDefault();
                showSection(section, this);
            }
        });
    });

    // Load attendance table
    async function loadAttendanceTable() {
    const date = document.getElementById('attDateFilter').value;
    const search = document.getElementById('attSearch').value;
    let url = '<%= request.getContextPath() %>/teacher/attendance';
    let params = [];
    if (date) params.push('date=' + encodeURIComponent(date));
    if (search) params.push('search=' + encodeURIComponent(search));
    if (params.length) url += '?' + params.join('&');
    const response = await fetch(url);
    const html = await response.text();
    document.getElementById('attendanceTableContainer').innerHTML = html;
}

    // Load attendance table
    async function loadStudentsTable() {
    const search = document.getElementById('studentSearch').value;
    let url = '<%= request.getContextPath() %>/teacher/students';
    if (search) {
        url += '?search=' + encodeURIComponent(search);
    }
    const response = await fetch(url);
    document.getElementById('studentsTableContainer').innerHTML = await response.text();
}
    
    function updateStudentSemesterOptions() {
        const classValue = document.getElementById('studentClassSelect').value;
        const semesterSelect = document.getElementById('studentSemesterSelect');
        const isLongProgram = (classValue === 'BCA' || classValue === 'BBA');
        const maxSem = isLongProgram ? 6 : 4;
        
        semesterSelect.innerHTML = '<option value="">Select Semester</option>';
        for (let i = 1; i <= maxSem; i++) {
            const option = document.createElement('option');
            option.value = 'Sem' + i;
            option.textContent = 'Sem' + i;
            semesterSelect.appendChild(option);
        }
    }
    
    function exportAttendanceCSV() {
        const date = document.getElementById('attDateFilter').value;
        const search = document.getElementById('attSearch').value;
        let url = '<%= request.getContextPath() %>/exportAttendanceCSV';
        let params = [];
        if (date) params.push('date=' + encodeURIComponent(date));
        if (search) params.push('search=' + encodeURIComponent(search));
        if (params.length) url += '?' + params.join('&');
        window.location.href = url;
    }
    function updateSemesterOptions() {
        const classValue = document.getElementById('classSelect').value;
        const semesterSelect = document.getElementById('semesterSelect');
        const isLongProgram = (classValue === 'BCA' || classValue === 'BBA');
        const maxSem = isLongProgram ? 6 : 4;
        
        semesterSelect.innerHTML = '<option value="">Select Semester</option>';
        for (let i = 1; i <= maxSem; i++) {
            const option = document.createElement('option');
            option.value = 'Sem' + i;
            option.textContent = 'Sem' + i;
            semesterSelect.appendChild(option);
        }
    }
    // Delete student (called from table)
    function deleteStudent(studentId) {
    if (confirm('Delete this student? All attendance records will be removed.')) {
        fetch('<%= request.getContextPath() %>/teacher/student?action=delete&studentId=' + encodeURIComponent(studentId), { method: 'GET' })
            .then(() => {
                // Reload the students table
                loadStudentsTable();
                // Decrement the total students count
                let countSpan = document.getElementById('totalStudentsCount');
                if (countSpan) {
                    let currentCount = parseInt(countSpan.innerText);
                    countSpan.innerText = currentCount - 1;
                }
            });
    }
}

    // Show server message if any (from session)
    <% if(session.getAttribute("message") != null) { %>
        const alertDiv = document.createElement('div');
        alertDiv.className = 'alert alert-success';
        alertDiv.innerHTML = '<%= session.getAttribute("message") %>';
        document.getElementById('alertMsg').appendChild(alertDiv);
        setTimeout(() => alertDiv.remove(), 3000);
        <% session.removeAttribute("message"); %>
    <% } %>
    <% if(session.getAttribute("error") != null) { %>
        const alertDiv2 = document.createElement('div');
        alertDiv2.className = 'alert alert-error';
        alertDiv2.innerHTML = '<%= session.getAttribute("error") %>';
        document.getElementById('alertMsg').appendChild(alertDiv2);
        setTimeout(() => alertDiv2.remove(), 3000);
        <% session.removeAttribute("error"); %>
    <% } %>
</script>
</body>
</html>