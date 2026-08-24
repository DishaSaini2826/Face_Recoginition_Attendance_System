<%@ page import="com.attendance.dao.StudentDAO, com.attendance.model.Student, com.attendance.dao.TeacherDAO, com.attendance.model.Teacher, java.util.List" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.attendance.dao.AttendanceDAO" %>
<%@ page import="com.attendance.dao.SubjectDAO" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("admin")) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    AttendanceDAO attDao = new AttendanceDAO();
    int todayCount = attDao.getTodayAttendanceCount();
    StudentDAO sdao = new StudentDAO();
    TeacherDAO tdao = new TeacherDAO();
    List<Student> allStudents = sdao.getAllStudents();
    List<Teacher> allTeachers = tdao.getAllTeachers();
    String[] classes = {"BBA", "BCA", "MBA", "MCA"};
    String[] subjects = {"Python", "Data Science", "Major Project"};
%>
<!DOCTYPE html>
<html>
<head>
    <title>Admin Dashboard - MarkMe</title>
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

        /* Stats cards - always visible */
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

        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            font-weight: 600;
            display: block;
            margin-bottom: 8px;
            color: #1e293b;
        }
        input, select {
            width: 100%;
            padding: 12px 15px;
            border: 1.5px solid #e5e7eb;
            border-radius: 18px;
            font-size: 0.95rem;
            font-family: 'Inter', sans-serif;
            transition: 0.2s;
        }
        input:focus, select:focus {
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
        /* Enhanced delete button for table rows */
        table button {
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
        table button:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 10px rgba(239,68,68,0.4);
        }
        table button::before {
            font-family: "Font Awesome 6 Free";
            content: "\f1f8";
            font-weight: 900;
            margin-right: 6px;
        }
        .alert {
            padding: 12px;
            border-radius: 16px;
            margin-bottom: 20px;
        }
        .alert-success { background: #d1fae5; color: #065f46; border-left: 4px solid #10b981; }
        .alert-error { background: #fee2e2; color: #991b1b; border-left: 4px solid #ef4444; }

        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.6);
            backdrop-filter: blur(8px);
            justify-content: center;
            align-items: center;
            z-index: 1000;
        }
        .modal-content {
            background: white;
            border-radius: 32px;
            padding: 30px;
            width: 500px;
            max-width: 90%;
            box-shadow: 0 25px 40px rgba(0,0,0,0.2);
        }
        .modal-content input, .modal-content select {
            margin-bottom: 15px;
        }
        .modal-content button {
            margin-top: 10px;
        }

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
    padding: 4px 12px;
    border-radius: 20px;
    cursor: pointer;
}
.btn-delete:hover {
    transform: translateY(-2px);
}

    </style>
</head>
<body>
<div class="dashboard-container">
    <div class="sidebar">
        <div class="logo"><i class="fas fa-face-smile"></i> <span>MarkMe Admin</span></div>
        <nav>
            <a href="#" class="active" data-section="dashboard"><i class="fas fa-tachometer-alt"></i> <span>Dashboard</span></a>
            <a href="#" data-section="students"><i class="fas fa-users"></i> <span>Manage Students</span></a>
            <a href="#" data-section="teachers"><i class="fas fa-chalkboard-user"></i> <span>Manage Teachers</span></a>
            <a href="#" data-section="attendance"><i class="fas fa-calendar-check"></i> <span>View Attendance</span></a>
            <a href="#" data-section="messages"><i class="fas fa-envelope"></i> <span>Contact Messages</span></a>
            <a href="logout"><i class="fas fa-sign-out-alt"></i> <span>Logout</span></a>
        </nav>
    </div>

    <div class="main-content">
        <!-- Welcome Header -->
        <div class="welcome-card">
            <h2><i class="fas fa-shield-alt"></i> Admin Panel</h2>
            <div class="date-badge">
                <i class="fas fa-calendar-alt"></i> <%= new java.text.SimpleDateFormat("EEEE, MMM d, yyyy").format(new java.util.Date()) %>
            </div>
        </div>

        <!-- Stats Cards -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-users"></i></div>
                <div class="stat-info">
                    <h3 id="totalStudentsCount"><%= allStudents.size() %></h3>
                    <p>Total Students</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-chalkboard-user"></i></div>
                <div class="stat-info">
                    <h3 id="totalTeachersCount"><%= allTeachers.size() %></h3>
                    <p>Total Teachers</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-calendar-check"></i></div>
                <div class="stat-info">
                    <h3><%= todayCount %></h3>
                    <p>Today's Attendance</p>
                </div>
            </div>
        </div>

        <div id="alertMsg"></div>

        <!-- Dashboard Section -->
        <div id="dashboard-section" class="section active">
            <div class="card">
                <h3>Welcome, Admin</h3>
                <p>Manage students, teachers, and view attendance from the sidebar.</p>
            </div>
        </div>

        <!-- Manage Students Section -->
        <div id="students-section" class="section" style="display:none;">
            <div class="card">
                <h3><i class="fas fa-users"></i> Manage Students</h3>
                <button class="btn btn-success" onclick="openAddStudentModal()" style="margin-bottom:15px;"><i class="fas fa-plus"></i> Add New Student</button>
                <div class="filter-row">
    <div class="form-group">
        <label>Filter by Class</label>
        <select id="studentClassFilter" onchange="loadStudentsTable()">
            <option value="">All</option>
            <% for(String c : classes) { %>
                <option value="<%= c %>"><%= c %></option>
            <% } %>
        </select>
    </div>
    <div class="form-group">
        <label>Filter by Semester</label>
        <select id="studentSemesterFilter" onchange="loadStudentsTable()">
            <option value="">All</option>
            <option value="Sem1">Sem1</option>
            <option value="Sem2">Sem2</option>
            <option value="Sem3">Sem3</option>
            <option value="Sem4">Sem4</option>
            <option value="Sem5">Sem5</option>
            <option value="Sem6">Sem6</option>
        </select>
    </div>
    <div class="form-group">
        <label>Search</label>
        <input type="text" id="studentSearch" placeholder="Name or ID" onkeyup="loadStudentsTable()">
    </div>
</div>
                <div id="studentsTableContainer">Loading...</div>
            </div>
        </div>

        <!-- Manage Teachers Section -->
        <div id="teachers-section" class="section" style="display:none;">
    <div class="card">
        <h3><i class="fas fa-chalkboard-user"></i> Manage Teachers</h3>
        <button class="btn btn-success" onclick="openAddTeacherModal()" style="margin-bottom:15px;"><i class="fas fa-plus"></i> Add New Teacher</button>
        <div class="filter-row">
            <div class="form-group">
                <label>Filter by Class</label>
                <select id="teacherClassFilter" onchange="loadTeachersTable()">
                    <option value="">All</option>
                    <% for(String c : classes) { %>
                        <option value="<%= c %>"><%= c %></option>
                    <% } %>
                </select>
            </div>
            <div class="form-group">
                <label>Filter by Semester</label>
                <select id="teacherSemesterFilter" onchange="loadTeachersTable()">
                    <option value="">All</option>
                    <option value="Sem1">Sem1</option>
                    <option value="Sem2">Sem2</option>
                    <option value="Sem3">Sem3</option>
                    <option value="Sem4">Sem4</option>
                    <option value="Sem5">Sem5</option>
                    <option value="Sem6">Sem6</option>
                </select>
            </div>
            <div class="form-group">
                <label>Search by Name/ID</label>
                <input type="text" id="teacherSearch" placeholder="Name or ID" onkeyup="loadTeachersTable()">
            </div>
        </div>
        <div id="teachersTableContainer">Loading...</div>
    </div>
</div>

<!-- View Attendance Section -->
<div id="attendance-section" class="section" style="display:none;">
    <div class="card">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
            <h3><i class="fas fa-calendar-check"></i> View Attendance</h3>
            <button class="btn" onclick="exportAttendanceCSV()"><i class="fas fa-file-excel"></i> Export to CSV</button>
        </div>
        <div class="filter-row">
            <div class="form-group">
                <label>Class</label>
                <select id="attClassFilter" onchange="updateSemesterAndSubjects()">
                    <option value="">All</option>
                    <% for(String c : classes) { %>
                        <option value="<%= c %>"><%= c %></option>
                    <% } %>
                </select>
            </div>
            <div class="form-group">
                <label>Semester</label>
                <select id="attSemesterFilter" onchange="updateSubjectsAndLoadAttendance()">
                    <option value="">All</option>
                    <option value="Sem1">Sem1</option>
                    <option value="Sem2">Sem2</option>
                    <option value="Sem3">Sem3</option>
                    <option value="Sem4">Sem4</option>
                    <option value="Sem5">Sem5</option>
                    <option value="Sem6">Sem6</option>
                </select>
            </div>
            <div class="form-group">
                <label>Subject</label>
                <select id="attSubjectFilter" onchange="loadAttendanceTable()">
                    <option value="">All</option>
                </select>
            </div>
            <div class="form-group">
                <label>Date</label>
                <input type="date" id="attDateFilter" onchange="loadAttendanceTable()">
            </div>
        </div>
        <div id="attendanceTableContainer">Select filters to view attendance.</div>
    </div>
</div>
        <!-- Contact Messages Section -->
        <div id="messages-section" class="section" style="display:none;">
            <div class="card">
                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px;">
                    <h3><i class="fas fa-envelope"></i> Contact Messages</h3>
                    <button class="btn" onclick="exportMessages()"><i class="fas fa-file-excel"></i> Export to CSV</button>
                </div>
                <div id="messagesTableContainer">Loading...</div>
            </div>
        </div>
    </div>
</div>

<!-- Add Student Modal -->
<div id="addStudentModal" class="modal">
    <div class="modal-content">
        <h3>Add Student</h3>
        <form id="addStudentForm" enctype="multipart/form-data" method="post" action="<%= request.getContextPath() %>/admin/student?action=add">
            <div class="form-group"><input type="text" name="studentId" placeholder="Student ID" required></div>
            <div class="form-group"><input type="text" name="name" placeholder="Full Name" required></div>
            <div class="form-group"><input type="email" name="email" placeholder="Email" required></div>
            <div class="form-group">
                <select name="class" id="studentClassSelect" onchange="updateStudentSemesterOptions()" required>
                    <option value="">Select Class</option>
                    <% for(String c : classes) { %>
                        <option value="<%= c %>"><%= c %></option>
                    <% } %>
                </select>
            </div>
            <div class="form-group">
                <select name="semester" id="studentSemesterSelect" required>
                    <option value="">Select Semester</option>
                </select>
            </div>
            <div class="form-group"><input type="password" name="password" placeholder="Password" required></div>
            <div class="form-group"><input type="file" name="image" accept="image/jpeg" required></div>
            <button type="submit" class="btn">Add Student</button>
            <button type="button" class="btn btn-danger" onclick="closeModal('addStudentModal')" style="margin-left:10px;">Cancel</button>
        </form>
    </div>
</div>

<!-- Add Teacher Modal -->
<div id="addTeacherModal" class="modal">
    <div class="modal-content">
        <h3>Add Teacher</h3>
        <form id="addTeacherForm" method="post" action="<%= request.getContextPath() %>/admin/teacher?action=add">
            <div class="form-group"><input type="text" name="teacherId" placeholder="Teacher ID" required></div>
            <div class="form-group"><input type="text" name="name" placeholder="Full Name" required></div>
            <div class="form-group"><input type="email" name="email" placeholder="Email" required></div>
            <div class="form-group"><input type="password" name="password" placeholder="Password" required></div>
            
            <!-- Class -->
            <div class="form-group">
                <select name="assignedClass" id="teacherClassSelect" required>
                    <option value="">Select Class</option>
                    <% for(String c : classes) { %>
                        <option value="<%= c %>"><%= c %></option>
                    <% } %>
                </select>
            </div>
            
            <!-- Semester (depends on class) -->
            <div class="form-group">
                <select name="assignedSemester" id="teacherSemesterSelect" required>
                    <option value="">Select Semester</option>
                </select>
            </div>
            
            <!-- Subject (depends on class + semester) -->
            <div class="form-group">
                <select name="subject" id="teacherSubjectSelect" required>
                    <option value="">Select Subject</option>
                </select>
            </div>
            
            <button type="submit" class="btn">Add Teacher</button>
            <button type="button" class="btn btn-danger" onclick="closeModal('addTeacherModal')" style="margin-left:10px;">Cancel</button>
        </form>
    </div>
</div>
<script>
    // Section switching
    function showSection(sectionId, clickedElement) {
        document.querySelectorAll('.section').forEach(s => s.style.display = 'none');
        document.getElementById(sectionId + '-section').style.display = 'block';
        document.querySelectorAll('.sidebar nav a').forEach(a => a.classList.remove('active'));
        if (clickedElement) clickedElement.classList.add('active');
        if (sectionId === 'students') loadStudentsTable();
        if (sectionId === 'teachers') loadTeachersTable();
        if (sectionId === 'attendance') loadAttendanceTable();
        if (sectionId === 'messages') loadMessages();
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

    // Load tables
    async function loadStudentsTable() {
    const classFilter = document.getElementById('studentClassFilter').value;
    const semesterFilter = document.getElementById('studentSemesterFilter').value;
    const search = document.getElementById('studentSearch').value;
    let url = '<%= request.getContextPath() %>/admin/students?';
    let params = [];
    if (classFilter) params.push('class=' + encodeURIComponent(classFilter));
    if (semesterFilter) params.push('semester=' + encodeURIComponent(semesterFilter));
    if (search) params.push('search=' + encodeURIComponent(search));
    url += params.join('&');
    const resp = await fetch(url);
    document.getElementById('studentsTableContainer').innerHTML = await resp.text();
}

    async function loadTeachersTable() {
        const classFilter = document.getElementById('teacherClassFilter').value;
        const semesterFilter = document.getElementById('teacherSemesterFilter').value;
        const search = document.getElementById('teacherSearch').value;
        let url = '<%= request.getContextPath() %>/admin/teachers?';
        let params = [];
        if (classFilter) params.push('class=' + encodeURIComponent(classFilter));
        if (semesterFilter) params.push('semester=' + encodeURIComponent(semesterFilter));
        if (search) params.push('search=' + encodeURIComponent(search));
        url += params.join('&');
        const resp = await fetch(url);
        document.getElementById('teachersTableContainer').innerHTML = await resp.text();
    }

    async function loadMessages() {
        const response = await fetch('<%= request.getContextPath() %>/admin/messages');
        const html = await response.text();
        document.getElementById('messagesTableContainer').innerHTML = html;
    }

    // Delete functions
    function deleteStudent(id) {
        if (confirm('Delete this student?')) {
            fetch('<%= request.getContextPath() %>/admin/student?action=delete&studentId=' + encodeURIComponent(id), { method: 'GET' })
                .then(() => {
                    loadStudentsTable();
                    let countSpan = document.getElementById('totalStudentsCount');
                    let currentCount = parseInt(countSpan.innerText);
                    countSpan.innerText = currentCount - 1;
                });
        }
    }

    function deleteTeacher(id) {
        if (confirm('Delete this teacher?')) {
            fetch('<%= request.getContextPath() %>/admin/teacher?action=delete&teacherId=' + encodeURIComponent(id), { method: 'GET' })
                .then(() => {
                    loadTeachersTable();
                    let countSpan = document.getElementById('totalTeachersCount');
                    let currentCount = parseInt(countSpan.innerText);
                    countSpan.innerText = currentCount - 1;
                });
        }
    }

    function deleteMessage(id) {
        if (confirm('Delete this message?')) {
            fetch('<%= request.getContextPath() %>/admin/messages?action=delete&id=' + id, { method: 'GET' })
                .then(() => loadMessages());
        }
    }

 // Populate semester options based on class
    function updateTeacherSemesterOptions() {
        const classValue = document.getElementById('teacherClassSelect').value;
        const semesterSelect = document.getElementById('teacherSemesterSelect');
        const isLongProgram = (classValue === 'BCA' || classValue === 'BBA');
        const maxSem = isLongProgram ? 6 : 4;
        semesterSelect.innerHTML = '<option value="">Select Semester</option>';
        for (let i = 1; i <= maxSem; i++) {
            const option = document.createElement('option');
            option.value = 'Sem' + i;
            option.textContent = 'Sem' + i;
            semesterSelect.appendChild(option);
        }
        // After populating semesters, also load subjects if semester is already selected? Better to clear subject until both are selected.
        document.getElementById('teacherSubjectSelect').innerHTML = '<option value="">Select Subject</option>';
    }

    // Load subjects based on class AND semester
    async function loadSubjectsForTeacher() {
        const className = document.getElementById('teacherClassSelect').value;
        const semester = document.getElementById('teacherSemesterSelect').value;
        const subjectSelect = document.getElementById('teacherSubjectSelect');
        if (!className || !semester) {
            subjectSelect.innerHTML = '<option value="">Select Subject</option>';
            return;
        }
        try {
            const response = await fetch('<%= request.getContextPath() %>/getSubjects?class=' + encodeURIComponent(className) + '&semester=' + encodeURIComponent(semester));
            const subjects = await response.json();
            subjectSelect.innerHTML = '<option value="">Select Subject</option>';
            subjects.forEach(sub => {
                const option = document.createElement('option');
                option.value = sub;
                option.textContent = sub;
                subjectSelect.appendChild(option);
            });
        } catch (err) {
            console.error('Failed to load subjects', err);
        }
    }

    // Attach event listeners
    document.getElementById('teacherClassSelect').addEventListener('change', function() {
        updateTeacherSemesterOptions();
        loadSubjectsForTeacher();  // will be called again when semester changes, but here subjects will be empty because semester not selected yet
    });
    document.getElementById('teacherSemesterSelect').addEventListener('change', loadSubjectsForTeacher);

    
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
 // Update semester options based on class (if needed, but semester dropdown is fixed list)
    function updateSemesterAndSubjects() {
        const className = document.getElementById('attClassFilter').value;
        const semesterSelect = document.getElementById('attSemesterFilter');
        // Optionally, reset semester to "All" and reload subjects
        semesterSelect.value = "";
        loadSubjectsForAttendance(className, "");
    }

    function loadSubjectsForAttendance(className, semester) {
        let url = '<%= request.getContextPath() %>/getSubjects?class=' + encodeURIComponent(className);
        if (semester) {
            url += '&semester=' + encodeURIComponent(semester);
        }
        fetch(url)
            .then(response => response.json())
            .then(subjects => {
                const subjectSelect = document.getElementById('attSubjectFilter');
                subjectSelect.innerHTML = '<option value="">All</option>';
                subjects.forEach(sub => {
                    const option = document.createElement('option');
                    option.value = sub;
                    option.textContent = sub;
                    subjectSelect.appendChild(option);
                });
                loadAttendanceTable(); // reload attendance after subjects loaded
            })
            .catch(err => console.error('Failed to load subjects', err));
    }

    function updateSubjectsAndLoadAttendance() {
        const className = document.getElementById('attClassFilter').value;
        const semester = document.getElementById('attSemesterFilter').value;
        loadSubjectsForAttendance(className, semester);
    }

    // Modify loadAttendanceTable to include semester parameter
    async function loadAttendanceTable() {
    const classFilter = document.getElementById('attClassFilter').value;
    const semesterFilter = document.getElementById('attSemesterFilter').value;
    const subjectFilter = document.getElementById('attSubjectFilter').value;
    const dateFilter = document.getElementById('attDateFilter').value;
    let url = '<%= request.getContextPath() %>/admin/attendance?';
    let params = [];
    if (classFilter) params.push('class=' + encodeURIComponent(classFilter));
    if (semesterFilter) params.push('semester=' + encodeURIComponent(semesterFilter));
    if (subjectFilter) params.push('subject=' + encodeURIComponent(subjectFilter));
    if (dateFilter) params.push('date=' + encodeURIComponent(dateFilter));
    url += params.join('&');
    const resp = await fetch(url);
    document.getElementById('attendanceTableContainer').innerHTML = await resp.text();
}
    
    // Export functions
    function exportAttendanceCSV() {
    const classFilter = document.getElementById('attClassFilter').value;
    const semesterFilter = document.getElementById('attSemesterFilter').value;
    const subjectFilter = document.getElementById('attSubjectFilter').value;
    const dateFilter = document.getElementById('attDateFilter').value;
    let url = '<%= request.getContextPath() %>/exportAttendanceCSV';
    let params = [];
    if (classFilter) params.push('class=' + encodeURIComponent(classFilter));
    if (semesterFilter) params.push('semester=' + encodeURIComponent(semesterFilter));
    if (subjectFilter) params.push('subject=' + encodeURIComponent(subjectFilter));
    if (dateFilter) params.push('date=' + encodeURIComponent(dateFilter));
    if (params.length) url += '?' + params.join('&');
    window.location.href = url;
}

    function exportMessages() {
        window.location.href = '<%= request.getContextPath() %>/exportMessagesCSV';
    }

    // Modal controls
    function openAddStudentModal() { document.getElementById('addStudentModal').style.display = 'flex'; }
    function openAddTeacherModal() { document.getElementById('addTeacherModal').style.display = 'flex'; }
    function closeModal(id) { document.getElementById(id).style.display = 'none'; }
    window.onclick = function(e) { if(e.target.classList && e.target.classList.contains('modal')) e.target.style.display = 'none'; }

    // Initial load
    loadStudentsTable();
    loadTeachersTable();
    loadAttendanceTable();

    // Display session messages
    <% if(session.getAttribute("message") != null) { %>
        const msgDiv = document.createElement('div');
        msgDiv.className = 'alert alert-success';
        msgDiv.innerHTML = '<%= session.getAttribute("message") %>';
        document.getElementById('alertMsg').appendChild(msgDiv);
        setTimeout(() => msgDiv.remove(), 3000);
        <% session.removeAttribute("message"); %>
    <% } %>
    <% if(session.getAttribute("error") != null) { %>
        const errDiv = document.createElement('div');
        errDiv.className = 'alert alert-error';
        errDiv.innerHTML = '<%= session.getAttribute("error") %>';
        document.getElementById('alertMsg').appendChild(errDiv);
        setTimeout(() => errDiv.remove(), 3000);
        <% session.removeAttribute("error"); %>
    <% } %>
</script>
</body>
</html>