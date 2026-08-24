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

@SuppressWarnings("serial")
@WebServlet("/attendanceData")
public class AttendanceDataServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || !"student".equals(session.getAttribute("role"))) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        String studentId = (String) session.getAttribute("studentId");
        String subject = request.getParameter("subject");
        AttendanceDAO dao = new AttendanceDAO();
        
        int total = 0;
        int totalDays = 30; // default days per subject
        
        if (subject == null || subject.isEmpty()) {
            // Sum across all subjects
            String[] subjects = {"Python", "Data Science", "Major Project"};
            for (String sub : subjects) {
                total += dao.getAttendanceCountByStudentAndSubject(studentId, sub);
            }
            // For "All Subjects", totalDays = number of subjects * days per subject
            totalDays = subjects.length * 30;
        } else {
            total = dao.getAttendanceCountByStudentAndSubject(studentId, subject);
        }
        
        int percentage = totalDays > 0 ? (int) ((double) total / totalDays * 100) : 0;
        Map<String, Object> data = new HashMap<>();
        data.put("present", total);
        data.put("absent", totalDays - total);
        data.put("percentage", percentage);
        
        response.setContentType("application/json");
        new ObjectMapper().writeValue(response.getWriter(), data);
    }
}