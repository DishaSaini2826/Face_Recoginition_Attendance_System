package com.attendance.servlet;

import com.attendance.dao.ContactMessageDAO;
import com.attendance.model.ContactMessage;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@SuppressWarnings("serial")
@WebServlet("/exportMessagesCSV")
public class ExportMessagesCSVServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }

        ContactMessageDAO dao = new ContactMessageDAO();
        List<ContactMessage> messages = dao.getAllMessages();

        response.setContentType("text/csv");
        response.setHeader("Content-Disposition", "attachment; filename=messages_" + System.currentTimeMillis() + ".csv");
        PrintWriter out = response.getWriter();

        // CSV header
        out.println("ID,Student ID,Name,Class,Email,Message,Submitted At");

        // Data rows
        for (ContactMessage m : messages) {
            out.printf("%d,%s,%s,%s,%s,%s,%s\n",
                m.getId(),
                m.getStudentId() != null ? m.getStudentId() : "",
                m.getName(),
                m.getClassName() != null ? m.getClassName() : "",
                m.getEmail(),
                m.getMessage(),
                m.getSubmittedAt().toString());
        }
    }
}