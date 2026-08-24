package com.attendance.servlet;

import com.attendance.dao.AttendanceDAO;
import com.attendance.dao.StudentDAO;
import com.attendance.model.Attendance;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.stream.Collectors;

@SuppressWarnings("serial")
@WebServlet("/admin/attendance")
public class AdminAttendanceServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String classFilter = request.getParameter("class");
        String semesterFilter = request.getParameter("semester");
        String subjectFilter = request.getParameter("subject");
        String dateFilter = request.getParameter("date");

        AttendanceDAO dao = new AttendanceDAO();
        StudentDAO sdao = new StudentDAO();
        List<Attendance> all = dao.getAllAttendance();

        // Filter by class
        if (classFilter != null && !classFilter.isEmpty()) {
            all = all.stream()
                    .filter(a -> {
                        String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                        return classFilter.equals(studentClass);
                    })
                    .collect(Collectors.toList());
        }

        // Filter by semester
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            all = all.stream()
                    .filter(a -> {
                        String studentSemester = sdao.getStudentById(a.getStudentId()).getSemester();
                        return semesterFilter.equals(studentSemester);
                    })
                    .collect(Collectors.toList());
        }

        // Filter by subject
        if (subjectFilter != null && !subjectFilter.isEmpty()) {
            all = all.stream()
                    .filter(a -> subjectFilter.equals(a.getSubject()))
                    .collect(Collectors.toList());
        }

        // Filter by date
        if (dateFilter != null && !dateFilter.isEmpty()) {
            all = all.stream()
                    .filter(a -> dateFilter.equals(a.getDate().toString()))
                    .collect(Collectors.toList());
        }

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<table class='table'><thead>");
        out.println("<tr><th>Student ID</th><th>Name</th><th>Class</th><th>Semester</th><th>Subject</th><th>Date</th><th>Time</th><th>Status</th></tr>");
        out.println("</thead><tbody>");
        if (all.isEmpty()) {
            out.println("<tr><td colspan='8'>No attendance records found.</tr>");
        } else {
            for (Attendance a : all) {
                String name = sdao.getStudentById(a.getStudentId()).getName();
                String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                String semester = sdao.getStudentById(a.getStudentId()).getSemester();
                out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>",
                    a.getStudentId(), name, studentClass, semester != null ? semester : "-",
                    a.getSubject(), a.getDate(), a.getTime(), a.getStatus());
            }
        }
        out.println("</tbody></table>");
    }
}