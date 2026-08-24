package com.attendance.servlet;

import com.attendance.dao.AttendanceDAO;
import com.attendance.dao.StudentDAO;
import com.attendance.dao.TeacherDAO;
import com.attendance.model.Attendance;
import com.attendance.model.Teacher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.stream.Collectors;

@SuppressWarnings("serial")
@WebServlet("/teacher/attendance")
public class TeacherAttendanceServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"teacher".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String teacherId = (String) session.getAttribute("teacherId");
        TeacherDAO tdao = new TeacherDAO();
        Teacher teacher = tdao.getTeacherById(teacherId);
        String teacherClass = teacher.getAssignedClass();
        String teacherSubject = teacher.getSubjectTaught();

        String subjectFilter = request.getParameter("subject");
        String dateFilter = request.getParameter("date");
        String search = request.getParameter("search"); // new search parameter

        AttendanceDAO dao = new AttendanceDAO();
        StudentDAO sdao = new StudentDAO();
        List<Attendance> all = dao.getAllAttendance();

        // Filter by teacher's class
        List<Attendance> filtered = all.stream()
                .filter(a -> {
                    String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                    return teacherClass.equals(studentClass);
                })
                .collect(Collectors.toList());

        // Apply subject filter (if teacher teaches multiple subjects, keep dropdown; otherwise restrict)
        if (subjectFilter != null && !subjectFilter.isEmpty()) {
            filtered = filtered.stream()
                    .filter(a -> subjectFilter.equals(a.getSubject()))
                    .collect(Collectors.toList());
        } else {
            // By default, show only teacher's subject
            filtered = filtered.stream()
                    .filter(a -> teacherSubject.equals(a.getSubject()))
                    .collect(Collectors.toList());
        }

        // Apply date filter
        if (dateFilter != null && !dateFilter.isEmpty()) {
            filtered = filtered.stream()
                    .filter(a -> dateFilter.equals(a.getDate().toString()))
                    .collect(Collectors.toList());
        }

        // Apply search filter (by student name or ID)
        if (search != null && !search.trim().isEmpty()) {
            String lowerSearch = search.toLowerCase();
            filtered = filtered.stream()
                    .filter(a -> {
                        String name = sdao.getStudentById(a.getStudentId()).getName().toLowerCase();
                        String id = a.getStudentId().toLowerCase();
                        return name.contains(lowerSearch) || id.contains(lowerSearch);
                    })
                    .collect(Collectors.toList());
        }

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<table class='table'><thead>");
        out.println("<tr><th>Student ID</th><th>Name</th><th>Class</th><th>Subject</th><th>Date</th><th>Time</th><th>Status</th></tr>");
        out.println("</thead><tbody>");
        if (filtered.isEmpty()) {
            out.println("<tr><td colspan='7'>No attendance records found.</td></tr>");
        } else {
            for (Attendance a : filtered) {
                String name = sdao.getStudentById(a.getStudentId()).getName();
                String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td><span class='badge-present'>%s</span></td></tr>",
                    a.getStudentId(), name, studentClass, a.getSubject(), a.getDate(), a.getTime(), a.getStatus());
            }
        }
        out.println("</tbody></table>");
    }
}