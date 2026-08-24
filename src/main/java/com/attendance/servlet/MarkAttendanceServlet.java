package com.attendance.servlet;

import com.attendance.dao.AttendanceDAO;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/markAttendance")
public class MarkAttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"student".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }

        String studentId = (String) session.getAttribute("studentId");
        String subject = request.getParameter("subject");

        AttendanceDAO dao = new AttendanceDAO();
        boolean marked = dao.markAttendance(studentId, subject);
        Map<String, String> result = new HashMap<>();
        if (marked) {
            result.put("status", "success");
            result.put("message", "Attendance marked for " + subject);
        } else {
            result.put("status", "error");
            result.put("message", "Already marked today for " + subject);
        }
        response.setContentType("application/json");
        new ObjectMapper().writeValue(response.getWriter(), result);
    }
}