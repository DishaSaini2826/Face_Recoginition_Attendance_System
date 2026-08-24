package com.attendance.servlet;

import com.attendance.dao.StudentDAO;
import com.attendance.dao.TeacherDAO;
import com.attendance.model.Student;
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
@WebServlet("/teacher/students")
public class TeacherStudentsServlet extends HttpServlet {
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
        String teacherSemester = teacher.getAssignedSemester();
        
        StudentDAO dao = new StudentDAO();
        List<Student> allStudents = dao.getAllStudents();  // need this method
        List<Student> students = allStudents.stream()
                .filter(s -> teacherClass.equals(s.getClassName()))
                .filter(s -> teacherSemester == null || teacherSemester.isEmpty() || teacherSemester.equals(s.getSemester()))
                .collect(Collectors.toList());
        
        // Apply search filter
        String search = request.getParameter("search");
        if (search != null && !search.trim().isEmpty()) {
            String lowerSearch = search.toLowerCase();
            students = students.stream()
                    .filter(s -> s.getName().toLowerCase().contains(lowerSearch) ||
                                 s.getStudentId().toLowerCase().contains(lowerSearch))
                    .collect(Collectors.toList());
        }
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<table class='table'><thead><tr><th>ID</th><th>Name</th><th>Email</th><th>Class</th><th>Action</th></tr></thead><tbody>");
        if (students.isEmpty()) {
            out.println("<tr><td colspan='5' style='text-align:center;'>No students found.</td></tr>");
        } else {
            for (Student s : students) {
                out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td><button class='btn-delete' onclick='deleteStudent(\"%s\")'><i class='fas fa-trash-alt'></i> Delete</button></td></tr>",
                    s.getStudentId(), s.getName(), s.getEmail(), s.getClassName(), s.getStudentId());
            }
        }
        out.println("</tbody></table>");
    }
}