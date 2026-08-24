package com.attendance.servlet;

import com.attendance.dao.AttendanceDAO;
import com.attendance.model.Attendance;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@WebServlet("/attendance")
public class AttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @SuppressWarnings("deprecation")
	@Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            return;
        }
        String role = (String) session.getAttribute("role");
        String studentId = request.getParameter("studentId");
        String sessionStudentId = (String) session.getAttribute("studentId");
        Map<String, String> result = new HashMap<>();
        if ("student".equals(role) && studentId != null && studentId.equals(sessionStudentId)) {
            AttendanceDAO dao = new AttendanceDAO();
            boolean marked = dao.markAttendance(studentId);
            if (marked) {
                result.put("status", "success");
                result.put("message", "Attendance marked successfully!");
            } else {
                result.put("status", "error");
                result.put("message", "Already marked today or error occurred.");
            }
        } else {
            result.put("status", "error");
            result.put("message", "Unauthorized or invalid request.");
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        }
        response.setContentType("application/json");
        new ObjectMapper().writeValue(response.getWriter(), result);
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
            return;
        }
        
        String role = (String) session.getAttribute("role");
        String subject = request.getParameter("subject");
        String studentIdParam = request.getParameter("studentId");
        String dateParam = request.getParameter("date");
        AttendanceDAO dao = new AttendanceDAO();
        
     // AJAX request from student dashboard
        if ("student".equals(role) && studentIdParam != null) {
            List<Attendance> list;
            
            // If subject is empty or null → get all attendance for the student
            if (subject == null || subject.isEmpty()) {
                list = dao.getAttendanceByStudent(studentIdParam);
            } else {
                list = dao.getAttendanceByStudentAndSubject(studentIdParam, subject);
            }
            
            // Apply date filter if provided
            if (dateParam != null && !dateParam.isEmpty()) {
                LocalDate filterDate = LocalDate.parse(dateParam);
                list = list.stream()
                        .filter(a -> a.getDate().toLocalDate().equals(filterDate))
                        .collect(Collectors.toList());
            }
            
            // Sort by date descending (newest first)
            list.sort((a, b) -> b.getDate().compareTo(a.getDate()));
            
            response.setContentType("text/html");
            PrintWriter out = response.getWriter();
            out.println("<table class='attendance-table'>");
            out.println("<thead><tr><th>Date</th><th>Time</th><th>Subject</th><th>Status</th></tr></thead><tbody>");
            if (list.isEmpty()) {
                out.println("<tr><td colspan='4'>No records found for the selected criteria.</td></tr>");
            } else {
                for (Attendance a : list) {
                    out.printf("<tr><td>%s</td><td>%s</td><td>%s</td><td><span class='badge-present'>%s</span></td></tr>",
                        a.getDate(), a.getTime(),
                        a.getSubject() != null ? a.getSubject() : "N/A",
                        a.getStatus());
                }
            }
            out.println("</tbody></table>");
            return;
        }
        
        // Legacy behaviour for admin or student without subject
        if ("student".equals(role)) {
            String studentId = (String) session.getAttribute("studentId");
            request.setAttribute("attendanceList", dao.getAttendanceByStudent(studentId));
            request.getRequestDispatcher("viewAttendance.jsp").forward(request, response);
        } else if ("admin".equals(role)) {
            request.setAttribute("attendanceList", dao.getAllAttendance());
            request.getRequestDispatcher("viewAttendance.jsp").forward(request, response);
        } else {
            response.sendRedirect(request.getContextPath() + "/index.jsp");
        }
    }
}