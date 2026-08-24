package com.attendance.dao;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SubjectDAO {

	public List<String> getSubjectsByClassAndSemester(String className, String semester) {
	    List<String> subjects = new ArrayList<>();
	    String sql = "SELECT subject_name FROM subject_master WHERE class_name = ? AND semester = ? ORDER BY subject_name";
	    try (Connection conn = DBConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, className);
	        ps.setString(2, semester);
	        ResultSet rs = ps.executeQuery();
	        while (rs.next()) {
	            subjects.add(rs.getString("subject_name"));
	        }
	    } catch (Exception e) {
	        e.printStackTrace();
	    }
	    return subjects;
	}
}