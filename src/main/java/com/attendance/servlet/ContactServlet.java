package com.attendance.servlet;

import com.attendance.dao.ContactDAO;
import com.attendance.model.ContactMessage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

@WebServlet("/contact")
public class ContactServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String studentId = request.getParameter("studentId");
        String name = request.getParameter("name");
        String className = request.getParameter("class");
        String email = request.getParameter("email");
        String message = request.getParameter("message");

        
        ContactMessage cm = new ContactMessage();
        cm.setStudentId(studentId);
        cm.setName(name);
        cm.setClassName(className);
        cm.setEmail(email);
        cm.setMessage(message);

        ContactDAO dao = new ContactDAO();
        dao.saveMessage(cm);

        HttpSession session = request.getSession();
        session.setAttribute("contactSuccess", "Your message has been sent. We'll get back to you soon!");
        response.sendRedirect(request.getContextPath() + "/index.jsp");
    }
}