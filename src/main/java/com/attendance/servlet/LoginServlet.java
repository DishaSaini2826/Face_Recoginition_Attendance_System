package com.attendance.servlet;

import com.attendance.dao.StudentDAO;
import com.attendance.dao.TeacherDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String role = request.getParameter("role");
        String id = request.getParameter("id");
        String password = request.getParameter("password");
        HttpSession session = request.getSession();

        if ("admin".equals(role)) {
            if ("admin".equals(id) && "admin123".equals(password)) {
                session.setAttribute("role", "admin");
                session.setAttribute("user", id);
                response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp");
            } else {
                session.setAttribute("loginError", "Invalid Admin Credentials");
                session.setAttribute("errorRole", "admin");
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            }
        } else if ("teacher".equals(role)) {
            TeacherDAO tdao = new TeacherDAO();
            if (tdao.validateTeacher(id, password)) {
                session.setAttribute("role", "teacher");
                session.setAttribute("teacherId", id);
                response.sendRedirect(request.getContextPath() + "/teacherDashboard.jsp");
            } else {
                session.setAttribute("loginError", "Invalid Teacher Credentials");
                session.setAttribute("errorRole", "teacher");
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            }
        }  else if ("student".equals(role)) {
            String className = request.getParameter("class");
            StudentDAO dao = new StudentDAO();
            if (dao.validateStudent(id, password, className)) {
                // Use the existing 'session' variable (already declared earlier in doPost)
                session = request.getSession();
                session.setAttribute("role", "student");
                session.setAttribute("studentId", id);
                response.sendRedirect(request.getContextPath() + "/studentDashboard.jsp");
            } else {
                session.setAttribute("loginError", "Invalid Student Credentials");
                session.setAttribute("errorRole", "student");
                response.sendRedirect(request.getContextPath() + "/index.jsp");
            }
        }
    }
        
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }
}