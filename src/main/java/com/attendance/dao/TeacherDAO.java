package com.attendance.dao;

import com.attendance.model.Teacher;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class TeacherDAO {
    public boolean validateTeacher(String teacherId, String password) {
        String sql = "SELECT * FROM teacher WHERE teacher_id = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, teacherId);
            ps.setString(2, password);
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } catch (Exception e) { e.printStackTrace(); return false; }
    }

    public Teacher getTeacherById(String teacherId) {
    	String sql = "SELECT teacher_id, name, email,password, subject_taught, assigned_class, assigned_semester FROM teacher WHERE teacher_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, teacherId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                Teacher t = new Teacher();
                t.setTeacherId(rs.getString("teacher_id"));
                t.setName(rs.getString("name"));
                t.setEmail(rs.getString("email"));
                t.setPassword(rs.getString("password"));
                t.setSubjectTaught(rs.getString("subject_taught"));
                t.setAssignedClass(rs.getString("assigned_class"));
                t.setAssignedSemester(rs.getString("assigned_semester"));
                return t;
            }
        } catch (Exception e) { e.printStackTrace(); }
        return null;
    }

    public List<Teacher> getAllTeachers() {
        List<Teacher> list = new ArrayList<>();
        String sql = "SELECT * FROM teacher";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Teacher t = new Teacher();
                t.setTeacherId(rs.getString("teacher_id"));
                t.setName(rs.getString("name"));
                t.setEmail(rs.getString("email"));
                t.setSubjectTaught(rs.getString("subject_taught"));
                t.setAssignedClass(rs.getString("assigned_class"));
                t.setAssignedSemester(rs.getString("assigned_semester"));
                list.add(t);
            }
        } catch (Exception e) { e.printStackTrace(); }
        return list;
    }

    public boolean addTeacher(Teacher teacher) {
        String sql = "INSERT INTO teacher (teacher_id, name, email, password, subject_taught, assigned_class, assigned_semester) VALUES (?,?,?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, teacher.getTeacherId());
            ps.setString(2, teacher.getName());
            ps.setString(3, teacher.getEmail());
            ps.setString(4, teacher.getPassword());
            ps.setString(5, teacher.getSubjectTaught());
            ps.setString(6, teacher.getAssignedClass());
            ps.setString(7, teacher.getAssignedSemester());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public boolean deleteTeacher(String teacherId) {
        String sql = "DELETE FROM teacher WHERE teacher_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, teacherId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { e.printStackTrace(); return false; }
    }
}