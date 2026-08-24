package com.attendance.servlet;

import com.attendance.dao.TeacherDAO;
import com.attendance.model.Teacher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@SuppressWarnings("serial")
@WebServlet("/admin/teacher")
public class AdminTeacherServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(); // get or create session

        if ("add".equals(action)) {
            try {
                Teacher teacher = new Teacher();
                teacher.setTeacherId(request.getParameter("teacherId"));
                teacher.setName(request.getParameter("name"));
                teacher.setEmail(request.getParameter("email"));
                teacher.setPassword(request.getParameter("password"));
                teacher.setSubjectTaught(request.getParameter("subject"));
                teacher.setAssignedClass(request.getParameter("assignedClass"));
                teacher.setAssignedSemester(request.getParameter("assignedSemester"));

                TeacherDAO dao = new TeacherDAO();
                boolean success = dao.addTeacher(teacher);
                if (success) {
                    session.setAttribute("message", "Teacher added successfully!");
                } else {
                    session.setAttribute("error", "Failed to add teacher (duplicate ID).");
                }
            } catch (Exception e) {
                e.printStackTrace();
                session.setAttribute("error", "Error: " + e.getMessage());
            }
            response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
        } else if ("delete".equals(action)) {
            String teacherId = request.getParameter("teacherId");
            new TeacherDAO().deleteTeacher(teacherId);
            response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("delete".equals(action)) {
            String teacherId = request.getParameter("teacherId");
            new TeacherDAO().deleteTeacher(teacherId);
            response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
        } else {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
}