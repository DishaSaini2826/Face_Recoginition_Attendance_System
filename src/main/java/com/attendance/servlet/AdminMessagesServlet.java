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

@WebServlet("/admin/messages")
public class AdminMessagesServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"admin".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String action = request.getParameter("action");
        if ("delete".equals(action)) {
            String idParam = request.getParameter("id");
            if (idParam != null) {
                int id = Integer.parseInt(idParam);
                ContactMessageDAO dao = new ContactMessageDAO();
                if (dao.deleteMessage(id)) {
                    session.setAttribute("message", "Message deleted successfully!");
                } else {
                    session.setAttribute("error", "Failed to delete message.");
                }
                response.sendRedirect(request.getContextPath() + "/adminDashboard.jsp#messages");
            }
            return;
        }

        // Return HTML table for AJAX
        ContactMessageDAO dao = new ContactMessageDAO();
        List<ContactMessage> messages = dao.getAllMessages();
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        if (messages.isEmpty()) {
            out.println("<p class='no-data'>No messages yet.</p>");
            return;
        }
        out.println("<table class='table'>");
        out.println("<thead>");
        out.println("<tr><th>ID</th><th>Student ID</th><th>Name</th><th>Class</th><th>Email</th><th>Message</th><th>Submitted</th><th>Action</th></tr>");
        out.println("</thead><tbody>");
        int rowNum = 1;
        for (ContactMessage msg : messages) {
            out.printf("<tr>");
            out.printf("<td>%d</td>", rowNum++);  // display serial number
            out.printf("<td>%s</td>", msg.getStudentId() != null ? msg.getStudentId() : "-");
            out.printf("<td>%s</td>", msg.getName());
            out.printf("<td>%s</td>", msg.getClassName() != null ? msg.getClassName() : "-");
            out.printf("<td>%s</td>", msg.getEmail());
            out.printf("<td>%s</td>", msg.getMessage());
            out.printf("<td>%s</td>", msg.getSubmittedAt());
            out.printf("<td><button class='btn-delete' onclick='deleteMessage(%d)'>Delete</button></td>", msg.getId());
            out.printf("</tr>");
        }
        out.println("</tbody></table>");
    }
}