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
@WebServlet("/exportAttendanceCSV")
public class ExportAttendanceCSVServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        String role = (String) session.getAttribute("role");
        if (!"admin".equals(role) && !"teacher".equals(role)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String teacherClass = null;
        String teacherSubject = null;
        if ("teacher".equals(role)) {
            String teacherId = (String) session.getAttribute("teacherId");
            TeacherDAO tdao = new TeacherDAO();
            Teacher teacher = tdao.getTeacherById(teacherId);
            teacherClass = teacher.getAssignedClass();
            teacherSubject = teacher.getSubjectTaught();
        }

        String classFilter = request.getParameter("class");
        String subjectFilter = request.getParameter("subject");
        String dateFilter = request.getParameter("date");
        String search = request.getParameter("search");

        AttendanceDAO dao = new AttendanceDAO();
        StudentDAO sdao = new StudentDAO();
        List<Attendance> all = dao.getAllAttendance();

        // Apply filters
     // Prepare final copies for lambda
        final String finalTeacherClass = teacherClass;
        final String finalTeacherSubject = teacherSubject;

        List<Attendance> filtered = all.stream()
                .filter(a -> {
                    if ("teacher".equals(role)) {
                        String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                        if (!finalTeacherClass.equals(studentClass)) return false;
                        if (!finalTeacherSubject.equals(a.getSubject())) return false;
                    } else {
                        if (classFilter != null && !classFilter.isEmpty()) {
                            String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
                            if (!classFilter.equals(studentClass)) return false;
                        }
                        if (subjectFilter != null && !subjectFilter.isEmpty()) {
                            if (!subjectFilter.equals(a.getSubject())) return false;
                        }
                    }
                    if (dateFilter != null && !dateFilter.isEmpty()) {
                        if (!dateFilter.equals(a.getDate().toString())) return false;
                    }
                    return true;
                })
                .collect(Collectors.toList());
        // Apply search filter (by student name/ID)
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

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=attendance_" + System.currentTimeMillis() + ".csv");
        PrintWriter out = response.getWriter();
        out.write('\uFEFF'); // UTF-8 BOM
        out.println("Student ID,Name,Class,Subject,Date,Time,Status");

        for (Attendance a : filtered) {
            String name = sdao.getStudentById(a.getStudentId()).getName();
            String studentClass = sdao.getStudentById(a.getStudentId()).getClassName();
            out.printf("%s,%s,%s,%s,%s,%s,%s\n",
                    escapeCsv(a.getStudentId()),
                    escapeCsv(name),
                    escapeCsv(studentClass),
                    escapeCsv(a.getSubject()),
                    a.getDate(),
                    a.getTime(),
                    escapeCsv(a.getStatus()));
        }
    }

    private String escapeCsv(String value) {
        if (value == null) return "";
        if (value.contains(",") || value.contains("\"") || value.contains("\n")) {
            return "\"" + value.replace("\"", "\"\"") + "\"";
        }
        return value;
    }
}