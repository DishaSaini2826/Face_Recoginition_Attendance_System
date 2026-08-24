package com.attendance.dao;

import com.attendance.model.Student;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class StudentDAO {

	public boolean validateStudent(String studentId, String password, String className) {
	    String sql = "SELECT * FROM student WHERE student_id = ? AND password = ? AND class = ?";
	    try (Connection conn = DBConnection.getConnection();
	         PreparedStatement ps = conn.prepareStatement(sql)) {
	        ps.setString(1, studentId);
	        ps.setString(2, password);
	        ps.setString(3, className);
	        ResultSet rs = ps.executeQuery();
	        return rs.next();
	    } catch (Exception e) {
	        e.printStackTrace();
	        return false;
	    }
	}

    public Student getStudentById(String studentId) {
        String sql = "SELECT * FROM student WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Student s = new Student();
                s.setStudentId(rs.getString("student_id"));
                s.setName(rs.getString("name"));
                s.setPassword(rs.getString("password"));
                s.setImagePath(rs.getString("image_path"));
                s.setEmail(rs.getString("email"));
                s.setClassName(rs.getString("class"));
                s.setSemester(rs.getString("semester"));  // ← add semester
                return s;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addStudent(Student student) {
    	String sql = "INSERT INTO student (student_id, name, password, image_path, email, class, semester) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, student.getStudentId());
            ps.setString(2, student.getName());
            ps.setString(3, student.getPassword());
            ps.setString(4, student.getImagePath());
            ps.setString(5, student.getEmail());
            ps.setString(6, student.getClassName());
            ps.setString(7, student.getSemester());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public List<Student> getAllStudents() {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM student";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Student s = new Student();
                s.setStudentId(rs.getString("student_id"));
                s.setName(rs.getString("name"));
                s.setImagePath(rs.getString("image_path"));
                s.setEmail(rs.getString("email"));
                s.setClassName(rs.getString("class"));
                s.setSemester(rs.getString("semester"));
                list.add(s);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Student> getStudentsByClass(String className) {
        List<Student> list = new ArrayList<>();
        String sql = "SELECT * FROM student WHERE class = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, className);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Student s = new Student();
                s.setStudentId(rs.getString("student_id"));
                s.setName(rs.getString("name"));
                s.setEmail(rs.getString("email"));
                s.setClassName(rs.getString("class"));
                s.setSemester(rs.getString("semester"));
                list.add(s);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean deleteStudent(String studentId) {
        String sql = "DELETE FROM student WHERE student_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}