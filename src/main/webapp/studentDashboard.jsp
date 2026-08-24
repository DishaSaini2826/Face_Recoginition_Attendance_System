<%@ page import="com.attendance.dao.StudentDAO, com.attendance.model.Student, java.util.List, com.attendance.dao.AttendanceDAO" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="com.attendance.dao.SubjectDAO" %>
<%@ page import="java.util.List" %>
<%
    String role = (String) session.getAttribute("role");
    if(role == null || !role.equals("student")) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }
    String studentId = (String) session.getAttribute("studentId");
    StudentDAO dao = new StudentDAO();
    Student student = dao.getStudentById(studentId);
    AttendanceDAO attDao = new AttendanceDAO();
    String className = student.getClassName();      // e.g., "BCA"
    String semester = student.getSemester();        // e.g., "Sem3"
    SubjectDAO subjectDAO = new SubjectDAO();
    List<String> subjects = subjectDAO.getSubjectsByClassAndSemester(className, semester);
%>
<!DOCTYPE html>
<html>
<head>
    <title>Student Dashboard - MarkMe</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,300;14..32,400;14..32,600;14..32,700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0-beta3/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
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

        /* Sidebar Modern Glassmorphism */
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
            width: 100px;
            display: inline-block;
        }

        .subject-select {
            margin: 20px 0;
        }
        .subject-select label {
            font-weight: 600;
            margin-right: 15px;
            color: #1e293b;
        }
        select {
            padding: 10px 20px;
            border-radius: 40px;
            border: 1px solid #cbd5e1;
            background: white;
            font-family: 'Inter', sans-serif;
            font-size: 0.9rem;
            cursor: pointer;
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
            transition: all 0.3s;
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

        /* Filter row styles */
       .filter-row {
    display: flex;
    flex-direction: row;
    gap: 20px;
    align-items: center;
    margin-bottom: 20px;
}
.filter-row .subject-select,
.filter-row .date-select {
    flex: 1 1 0;
    min-width: 120px;   /* prevents them from becoming too narrow */
}

.filter-row .date-select {
    flex: 1;                    /* Same width as subject */
    min-width: 0;
}

.filter-row label {
    font-weight: 600;
    display: block;
    margin-bottom: 10px;
}
.filter-row select, 
.filter-row input {
    width: 100%;
    padding: 10px 20px;
    border-radius: 40px;
    border: 1px solid #cbd5e1;
}
.date-select > div {
    display: flex;
    flex-direction: row;
    flex-wrap: nowrap;
    gap: 8px;
    align-items: center;
}
.date-select input {
    flex: 1;
    min-width: 0;
    width: auto;        /* override width:100% */
}

.date-select .btn-clear {
    white-space: nowrap;
    flex-shrink: 0;
}
        .btn-clear:hover {
            background: #475569;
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
        .badge-present {
            background: #d1fae5;
            color: #065f46;
            padding: 4px 12px;
            border-radius: 30px;
            font-size: 0.8rem;
            font-weight: 600;
        }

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
            text-align: center;
            box-shadow: 0 25px 40px rgba(0,0,0,0.2);
            animation: fadeIn 0.3s;
        }
        video, canvas {
            width: 100%;
            max-width: 400px;
            border-radius: 20px;
            margin: 15px 0;
            box-shadow: 0 8px 20px rgba(0,0,0,0.1);
        }

        .alert {
            position: fixed;
            top: 20px;
            right: 20px;
            padding: 14px 24px;
            border-radius: 60px;
            background: white;
            box-shadow: 0 8px 20px rgba(0,0,0,0.15);
            z-index: 1100;
            display: none;
            font-weight: 500;
            animation: slideIn 0.3s;
        }
        .alert-success { background: #d1fae5; color: #065f46; border-left: 4px solid #10b981; }
        .alert-error { background: #fee2e2; color: #991b1b; border-left: 4px solid #ef4444; }

        @keyframes slideIn {
            from { right: -300px; opacity: 0; }
            to { right: 20px; opacity: 1; }
        }

        #loader {
            margin: 15px 0;
            font-weight: 600;
            color: #667eea;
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
        .chart-container {
    max-width: 400px;
    margin: 0 auto;
    padding: 20px 0;
}

    </style>
</head>
<body>
<div class="dashboard-container">
    <div class="sidebar">
        <div class="logo"><i class="fas fa-face-smile"></i> <span>MarkMe</span></div>
        <nav>
            <a href="#" class="active" data-section="profile"><i class="fas fa-user"></i> <span>My Profile</span></a>
            <a href="#" data-section="mark"><i class="fas fa-camera"></i> <span>Mark Attendance</span></a>
            <a href="#" data-section="view"><i class="fas fa-calendar-check"></i> <span>View Attendance</span></a>
            <a href="#" data-section="chart"><i class="fas fa-chart-pie"></i> <span>Attendance Chart</span></a>
            <a href="logout"><i class="fas fa-sign-out-alt"></i> <span>Logout</span></a>
        </nav>
    </div>

    <div class="main-content">
        <div class="welcome-card">
            <h2><i class="fas fa-graduation-cap"></i> Welcome, <%= student.getName() %>!</h2>
            <div class="date-badge">
                <i class="fas fa-calendar-alt"></i> <%= new java.text.SimpleDateFormat("EEEE, MMM d, yyyy").format(new java.util.Date()) %>
            </div>
        </div>

        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-chart-line"></i></div>
                <div class="stat-info">
                    <h3 id="overallPercent">--</h3>
                    <p>Overall Attendance</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-calendar-check"></i></div>
                <div class="stat-info">
                    <h3 id="totalPresent">--</h3>
                    <p>Total Present</p>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon"><i class="fas fa-book"></i></div>
                <div class="stat-info">
                    <h3><%= subjects.size() %></h3>
                    <p>Subjects</p>
                </div>
            </div>
        </div>

        <div id="alertMsg"></div>

        <!-- Profile Section -->
        <div id="profile-section" class="section active">
            <div class="card">
                <h2><i class="fas fa-user-circle"></i> Student Details</h2>
                <p><strong>ID:</strong> <%= student.getStudentId() %></p>
                <p><strong>Name:</strong> <%= student.getName() %></p>
                <p><strong>Email:</strong> <%= student.getEmail() != null ? student.getEmail() : "Not provided" %></p>
                <p><strong>Class:</strong> <%= student.getClassName() + "-" + (student.getSemester() != null ? student.getSemester() : "Not assigned") %></p>
            </div>
        </div>

        <!-- Mark Attendance Section -->
        <div id="mark-section" class="section" style="display:none;">
            <div class="card">
                <h3><i class="fas fa-camera"></i> Mark Attendance with Face Recognition</h3>
                
    <div class="subject-select">
    <label>Select Subject:</label>
    <select id="attendanceSubject">
        <option value="" disabled selected>-- Select Subject --</option>
        <% for(String sub : subjects) { %>
            <option value="<%= sub %>"><%= sub %></option>
        <% } %>
    </select>
</div>
                <button class="btn btn-success" onclick="openModal()">Mark Attendance</button>
            </div>
        </div>

        <!-- View Attendance Section with Date Filter -->
        <div id="view-section" class="section" style="display:none;">
    <div class="card">
        <h3><i class="fas fa-calendar-check"></i> View Attendance</h3>
        <div class="filter-row">
            <div class="subject-select">
                <label>Subject:</label>
                <select id="viewSubject" onchange="loadAttendanceTable()">
                    <option value="" selected>-- All Subjects --</option>
                    <% for(String sub : subjects) { %>
                        <option value="<%= sub %>"><%= sub %></option>
                    <% } %>
                </select>
            </div>
            <div class="date-select">
                <label>Date:</label>
                <div>
                    <input type="date" id="viewDate" onchange="loadAttendanceTable()">
                    <button type="button" class="btn-clear" onclick="clearDateFilter()">Clear</button>
                </div>
            </div>
        </div>
        <div id="attendanceTableContainer">Select a subject to view records.</div>
    </div>
</div>
        <!-- Chart Section -->
        <div id="chart-section" class="section" style="display:none;">
            <div class="card">
                <h3><i class="fas fa-chart-pie"></i> Attendance Overview</h3>
                <div class="subject-select">
    <label>Select Subject:</label>
    <select id="chartSubject" onchange="loadChart()">
        <option value="" selected>-- All Subjects --</option>
        <% for(String sub : subjects) { %>
            <option value="<%= sub %>"><%= sub %></option>
        <% } %>
    </select>
</div>
           
    <div class="chart-container">
    <canvas id="attendanceChart" width="400" height="400"></canvas>
</div>
</div>
                <p id="percentageText" style="margin-top: 15px; font-weight: 500;"></p>
            </div>
        </div>
    </div>


<!-- Face Recognition Modal -->
<div id="attendanceModal" class="modal">
    <div class="modal-content">
        <h3>Face Recognition</h3>
        <video id="video" width="400" height="300" autoplay></video>
        <canvas id="canvas" width="400" height="300" style="display:none;"></canvas>
        <div id="loader" style="display:none;">Processing...</div>
        <button class="btn btn-success" onclick="captureAndRecognize()">Capture and Recognize</button>
        <button class="btn btn-danger" onclick="closeModal()">Close</button>
        <input type="hidden" id="sessionStudentId" value="<%= student.getStudentId() %>">
    </div>
</div>

<script src="js/webcam.js"></script>
<script>
    function showSection(sectionId, clickedElement) {
        document.querySelectorAll('.section').forEach(s => s.style.display = 'none');
        document.getElementById(sectionId + '-section').style.display = 'block';
        document.querySelectorAll('.sidebar nav a').forEach(a => a.classList.remove('active'));
        if (clickedElement) clickedElement.classList.add('active');
        if (sectionId === 'view') loadAttendanceTable();
        if (sectionId === 'chart') loadChart();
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

    async function loadAttendanceTable() {
        const subject = document.getElementById('viewSubject').value;
        const date = document.getElementById('viewDate').value;
        let url = '<%= request.getContextPath() %>/attendance?subject=' + encodeURIComponent(subject) + '&studentId=<%= studentId %>';
        if (date) {
            url += '&date=' + encodeURIComponent(date);
        }
        try {
            const response = await fetch(url);
            const html = await response.text();
            document.getElementById('attendanceTableContainer').innerHTML = html;
        } catch (error) {
            document.getElementById('attendanceTableContainer').innerHTML = '<p style="color:red;">Error loading attendance.</p>';
        }
    }

    function clearDateFilter() {
        document.getElementById('viewDate').value = '';
        loadAttendanceTable();
    }

    let chart;
    async function loadChart() {
        const subject = document.getElementById('chartSubject').value;
        const response = await fetch('<%= request.getContextPath() %>/attendanceData?subject=' + encodeURIComponent(subject) + '&studentId=<%= studentId %>');
        const data = await response.json();
        document.getElementById('overallPercent').innerText = data.percentage + '%';
        document.getElementById('totalPresent').innerText = data.present;
        if (chart) chart.destroy();
        const ctx = document.getElementById('attendanceChart').getContext('2d');
        chart = new Chart(ctx, {
            type: 'doughnut',   // changed from 'pie' to 'doughnut' for a modern look
            data: {
                labels: ['Present', 'Absent'],
                datasets: [{
                    data: [data.present, data.absent],
                    backgroundColor: ['#2ecc71', '#e74c3c'],
                    borderWidth: 0
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                plugins: {
                    legend: { position: 'bottom' }
                }
            }
        });
    }

    function openModal() {
        const subject = document.getElementById('attendanceSubject').value;
        if (!subject) {
            showAlert('Please select a subject before marking attendance.', 'error');
            return;
        }
        const modal = document.getElementById('attendanceModal');
        modal.style.display = 'flex';
        modal.style.visibility = 'visible';    // force visibility
        modal.style.opacity = '1'; 
        startWebcam();
    }
    function closeModal() {
        document.getElementById('attendanceModal').style.display = 'none';
        let stream = document.getElementById('video').srcObject;
        if (stream) stream.getTracks().forEach(track => track.stop());
    }

    async function captureAndRecognize() {
    
        const video = document.getElementById('video');
        const canvas = document.getElementById('canvas');
        const width = video.videoWidth || 640;
        const height = video.videoHeight || 480;
        canvas.width = width; canvas.height = height;
        const context = canvas.getContext('2d');
        context.drawImage(video, 0, 0, width, height);
        const imageData = canvas.toDataURL('image/jpeg', 0.9);
        const blob = dataURLtoBlob(imageData);
        const formData = new FormData();
        formData.append('image', blob, 'face.jpg');
        formData.append('student_id', document.getElementById('sessionStudentId').value);
        
        
        showLoader();
        try {
            const response = await fetch('http://localhost:5000/recognize', { method: 'POST', body: formData });
            const result = await response.json();
            hideLoader();
            if (result.status === 'matched') {
                const recognizedId = result.student_id;
                const sessionId = document.getElementById('sessionStudentId').value;
                if (recognizedId === sessionId) {
                    // mark attendance
                } else {
                    showAlert('Face does not match logged-in student!', 'error');
                }
                console.log("Recognized ID: '" + recognizedId + "'");
                console.log("Session ID:   '" + sessionId + "'");
                console.log("Match?", recognizedId === sessionId);
                if (recognizedId === sessionId) {
                    const subject = document.getElementById('attendanceSubject').value;
                    const markResp = await fetch('<%= request.getContextPath() %>/markAttendance', { 
                        method: 'POST', 
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded' }, 
                        body: 'subject=' + encodeURIComponent(subject) 
                    });
                    const markResult = await markResp.json();
                    if (markResult.status === 'success') {
                        showAlert(markResult.message, 'success');
                        
                        // Refresh the chart (updates overall percentage & total present)
                        loadChart();
                        
                        // If the View Attendance section is visible, refresh its table
                        const viewSection = document.getElementById('view-section');
                        if (viewSection && viewSection.style.display !== 'none') {
                            loadAttendanceTable();
                        }
                    } else {
                        showAlert(markResult.message, 'error');
                    }
                    closeModal();
                } else {
                    showAlert('Face does not match logged-in student!', 'error');
                }
            } else if (result.message) {
                showAlert(result.message, 'error');   // shows the server's detailed message
            } else {
                showAlert('Face not recognized!', 'error');
            }       
            } catch(err) {
            hideLoader();
            showAlert('Error connecting to recognition server.', 'error');
        }
    }

    function dataURLtoBlob(dataURL) {
        const arr = dataURL.split(',');
        const mime = arr[0].match(/:(.*?);/)[1];
        const bstr = atob(arr[1]);
        let n = bstr.length;
        const u8arr = new Uint8Array(n);
        while (n--) u8arr[n] = bstr.charCodeAt(n);
        return new Blob([u8arr], { type: mime });
    }

    function showAlert(msg, type) {
        const alertDiv = document.getElementById('alertMsg');
        const iconClass = (type === 'success') ? 'check-circle' : 'exclamation-circle';
        alertDiv.className = `alert alert-${type}`;
        alertDiv.innerHTML = '<i class="fas fa-' + iconClass + '"></i> ' + msg;
        alertDiv.style.display = 'block';
        setTimeout(() => alertDiv.style.display = 'none', 3000);
    }

    function showLoader() {
        var loaderElem = document.getElementById('loader');
        if (loaderElem) {
            loaderElem.style.display = 'block';
        } else {
            console.error('Loader element not found');
        }
    }

    function hideLoader() {
        var loaderElem = document.getElementById('loader');
        if (loaderElem) {
            loaderElem.style.display = 'none';
        } else {
            console.error('Loader element not found');
        }
    }

    loadChart();
</script>
</body>
</html>