package com.attendance.servlet;

import com.attendance.dao.StudentDAO;
import com.attendance.model.Student;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;

@SuppressWarnings("serial")
@WebServlet("/teacher/student")
@MultipartConfig
public class TeacherStudentServlet extends HttpServlet {
    private static final String IMAGE_DIR = "C:\\face_attendance_images\\";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("add".equals(action)) {
            try {
                String studentId = request.getParameter("studentId");
                String name = request.getParameter("name");
                String password = request.getParameter("password");
                String email = request.getParameter("email");
                String className = request.getParameter("class");
                Part filePart = request.getPart("image");
                String semester = request.getParameter("semester");
                

                // Save image
                String fileName = studentId + ".jpg";
                String fullPath = IMAGE_DIR + fileName;
                File imageDir = new File(IMAGE_DIR);
                if (!imageDir.exists()) imageDir.mkdirs();
                filePart.write(fullPath);

                // Create student object
                Student student = new Student();
                student.setStudentId(studentId);
                student.setName(name);
                student.setPassword(password);
                student.setImagePath(fullPath);
                student.setEmail(email);
                student.setClassName(className);
                student.setSemester(semester);

                // Save to database
                StudentDAO dao = new StudentDAO();
                boolean success = dao.addStudent(student);
                if (success) {
                    session.setAttribute("message", "Student added successfully!");
                } else {
                    session.setAttribute("error", "Failed to add student. Duplicate ID or database error.");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("error", "Error: " + e.getMessage());
            }
            response.sendRedirect(request.getContextPath() + "/teacherDashboard.jsp");

        } else if ("delete".equals(action)) {
            String studentId = request.getParameter("studentId");
            StudentDAO dao = new StudentDAO();
            dao.deleteStudent(studentId);
            response.sendRedirect(request.getContextPath() + "/teacherDashboard.jsp");
        }
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("delete".equals(action)) {
            String studentId = request.getParameter("studentId");
            StudentDAO dao = new StudentDAO();
            dao.deleteStudent(studentId);
            response.sendRedirect(request.getContextPath() + "/teacherDashboard.jsp");
        }
    }
}