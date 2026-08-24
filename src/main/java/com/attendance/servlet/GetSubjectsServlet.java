package com.attendance.servlet;

import com.attendance.dao.SubjectDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@SuppressWarnings("serial")
@WebServlet("/getSubjects")
public class GetSubjectsServlet extends HttpServlet {
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String className = request.getParameter("class");
        String semester = request.getParameter("semester");
        response.setContentType("application/json");
        PrintWriter out = response.getWriter();
        
        if (className == null || className.isEmpty() || semester == null || semester.isEmpty()) {
            out.print("[]");
            return;
        }
        
        SubjectDAO subjectDAO = new SubjectDAO();
        List<String> subjects = subjectDAO.getSubjectsByClassAndSemester(className, semester);
        
        // Convert to JSON array
        StringBuilder json = new StringBuilder("[");
        for (int i = 0; i < subjects.size(); i++) {
            if (i > 0) json.append(",");
            json.append("\"").append(subjects.get(i)).append("\"");
        }
        json.append("]");
        out.print(json.toString());
    }
}