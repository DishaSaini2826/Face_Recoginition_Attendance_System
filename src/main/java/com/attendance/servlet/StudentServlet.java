package com.attendance.servlet;

import com.attendance.dao.StudentDAO;
import com.attendance.model.Student;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;

@WebServlet("/addStudent")
@MultipartConfig
public class StudentServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private static final String IMAGE_DIR = "C:\\face_attendance_images\\";

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String studentId = request.getParameter("studentId");
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String className = request.getParameter("class");
        String password = request.getParameter("password");
        Part filePart = request.getPart("image");

        String fileName = studentId + ".jpg";
        String fullPath = IMAGE_DIR + fileName;
        File imageDir = new File(IMAGE_DIR);
        if (!imageDir.exists()) imageDir.mkdirs();
        filePart.write(fullPath);

        Student student = new Student();
        student.setStudentId(studentId);
        student.setName(name);
        student.setEmail(email);
        student.setClassName(className);
        student.setPassword(password);
        student.setImagePath(fullPath);

        StudentDAO dao = new StudentDAO();
        if (dao.addStudent(student)) {
            request.setAttribute("message", "Student added successfully!");
        } else {
            request.setAttribute("error", "Failed to add student.");
        }
        request.getRequestDispatcher("addStudent.jsp").forward(request, response);
    }
}