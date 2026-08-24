package com.attendance.servlet;

import com.attendance.dao.StudentDAO;
import com.attendance.model.Student;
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
@WebServlet("/admin/students")
public class AdminDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String classFilter = request.getParameter("class");
        String semesterFilter = request.getParameter("semester");
        String search = request.getParameter("search");
        
        StudentDAO dao = new StudentDAO();
        List<Student> students = dao.getAllStudents();
        
        // Apply class filter
        if (classFilter != null && !classFilter.isEmpty()) {
            students = students.stream()
                    .filter(s -> classFilter.equals(s.getClassName()))
                    .collect(Collectors.toList());
        }
        
        // Apply semester filter
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            students = students.stream()
                    .filter(s -> semesterFilter.equals(s.getSemester()))
                    .collect(Collectors.toList());
        }
        
        // Apply search filter (by name or ID)
        if (search != null && !search.isEmpty()) {
            String lowerSearch = search.toLowerCase();
            students = students.stream()
                    .filter(s -> s.getName().toLowerCase().contains(lowerSearch) ||
                                 s.getStudentId().toLowerCase().contains(lowerSearch))
                    .collect(Collectors.toList());
        }
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<table class='table'><thead>");
        out.println("<tr><th>ID</th><th>Name</th><th>Email</th><th>Class</th><th>Semester</th><th>Action</th></tr>");
        out.println("</thead><tbody>");
        for (Student s : students) {
            out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td><button class='btn-delete' onclick='deleteStudent(\"%s\")'>Delete</button></td></tr>",
                s.getStudentId(), s.getName(), s.getEmail(), s.getClassName(),
                s.getSemester() != null ? s.getSemester() : "-", s.getStudentId());
        }
        out.println("</tbody></table>");
    }
}