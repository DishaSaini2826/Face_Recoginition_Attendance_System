<%@ page import="java.util.List, com.attendance.model.Attendance, com.attendance.dao.StudentDAO" %>
<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String role = (String) session.getAttribute("role");
    if (role == null) {
        response.sendRedirect("index.jsp");
        return;
    }

    @SuppressWarnings("unchecked")
    List<Attendance> list = (List<Attendance>) request.getAttribute("attendanceList");
    if (list == null) {
        list = new java.util.ArrayList<>();
    }

    StudentDAO sdao = new StudentDAO();
%>
<!DOCTYPE html>
<html>
<head>
    <title>View Attendance</title>
    <link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css"> 
</head>
<body>
    <div class="navbar">
        <h2>Attendance Records</h2>
        <div>
            <a href="<%= role.equals("admin") ? "adminDashboard.jsp" : "studentDashboard.jsp" %>">Back</a>
            <a href="logout">Logout</a>
        </div>
    </div>
    <div class="container">
        <div class="card">
            <table>
                <thead>
                    <tr><th>Student ID</th><th>Name</th><th>Date</th><th>Time</th><th>Status</th></tr>
                </thead>
                <tbody>
                <% if (list != null && !list.isEmpty()) {
                    for (Attendance a : list) { 
                        String name = sdao.getStudentById(a.getStudentId()).getName();
                %>
                    <tr>
                        <td><%= a.getStudentId() %></td>
                        <td><%= name %></td>
                        <td><%= a.getDate() %></td>
                        <td><%= a.getTime() %></td>
                        <td><%= a.getStatus() %></td>
                    </tr>
                <%      }
                   } else { %>
                    <tr><td colspan="5" style="text-align:center;">No attendance records found.</td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</body>
</html>