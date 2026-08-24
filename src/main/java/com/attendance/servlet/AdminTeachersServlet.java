package com.attendance.servlet;

import com.attendance.dao.TeacherDAO;
import com.attendance.model.Teacher;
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
@WebServlet("/admin/teachers")
public class AdminTeachersServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String classFilter = request.getParameter("class");
        String semesterFilter = request.getParameter("semester");
        String search = request.getParameter("search");

        TeacherDAO dao = new TeacherDAO();
        List<Teacher> teachers = dao.getAllTeachers();

        // Filter by assigned class
        if (classFilter != null && !classFilter.isEmpty()) {
            teachers = teachers.stream()
                    .filter(t -> classFilter.equals(t.getAssignedClass()))
                    .collect(Collectors.toList());
        }

        // Filter by assigned semester
        if (semesterFilter != null && !semesterFilter.isEmpty()) {
            teachers = teachers.stream()
                    .filter(t -> semesterFilter.equals(t.getAssignedSemester()))
                    .collect(Collectors.toList());
        }

        // Search by name or ID
        if (search != null && !search.isEmpty()) {
            String lowerSearch = search.toLowerCase();
            teachers = teachers.stream()
                    .filter(t -> t.getName().toLowerCase().contains(lowerSearch) ||
                                 t.getTeacherId().toLowerCase().contains(lowerSearch))
                    .collect(Collectors.toList());
        }

        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        out.println("<table class='table'><thead>");
        out.println("<tr><th>ID</th><th>Name</th><th>Email</th><th>Subject</th><th>Class</th><th>Semester</th><th>Action</th></tr>");
        out.println("</thead><tbody>");
        for (Teacher t : teachers) {
            out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td><button class='btn-delete' onclick='deleteTeacher(\"%s\")'>Delete</button></td></tr>",
                t.getTeacherId(), t.getName(), t.getEmail(), t.getSubjectTaught(),
                t.getAssignedClass(), t.getAssignedSemester() != null ? t.getAssignedSemester() : "-", t.getTeacherId());
        }
        out.println("</tbody></td>");
    }
}