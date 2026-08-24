package com.attendance.dao;

import com.attendance.model.Attendance;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AttendanceDAO {

    // ========== CHECK IF ALREADY MARKED (without subject - legacy) ==========
    // Keep only if needed, but avoid using it.
    public boolean isAttendanceMarkedToday(String studentId) {
        String sql = "SELECT * FROM attendance WHERE student_id = ? AND attendance_date = CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== LEGACY – DO NOT USE (creates NULL subject) ==========
    // If you must keep it, modify to insert a default subject like 'Not Specified'
    // Better to remove or deprecate.
    @Deprecated
    public boolean markAttendance(String studentId) {
        if (isAttendanceMarkedToday(studentId)) return false;
        String sql = "INSERT INTO attendance (student_id, attendance_date, attendance_time, status, subject) VALUES (?, CURDATE(), CURTIME(), 'Present', 'Not Specified')";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // ========== FIXED: getAttendanceByStudent includes subject ==========
    public List<Attendance> getAttendanceByStudent(String studentId) {
        List<Attendance> list = new ArrayList<>();
        String sql = "SELECT id, student_id, attendance_date, attendance_time, status, subject FROM attendance WHERE student_id = ? ORDER BY attendance_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Attendance a = new Attendance();
                a.setId(rs.getInt("id"));
                a.setStudentId(rs.getString("student_id"));
                a.setDate(rs.getDate("attendance_date"));
                a.setTime(rs.getTime("attendance_time"));
                a.setStatus(rs.getString("status"));
                a.setSubject(rs.getString("subject"));  // ✅ added
                list.add(a);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ========== FIXED: getAllAttendance includes subject ==========
    public List<Attendance> getAllAttendance() {
        List<Attendance> list = new ArrayList<>();
        String sql = "SELECT id, student_id, attendance_date, attendance_time, status, subject FROM attendance ORDER BY attendance_date DESC";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                Attendance a = new Attendance();
                a.setId(rs.getInt("id"));
                a.setStudentId(rs.getString("student_id"));
                a.setDate(rs.getDate("attendance_date"));
                a.setTime(rs.getTime("attendance_time"));
                a.setStatus(rs.getString("status"));
                a.setSubject(rs.getString("subject"));  // ✅ added
                list.add(a);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ========== NEW METHODS (already correct) ==========
    public boolean markAttendance(String studentId, String subject) {
        if (isAttendanceMarkedToday(studentId, subject)) return false;
        String sql = "INSERT INTO attendance (student_id, attendance_date, attendance_time, status, subject) VALUES (?, CURDATE(), CURTIME(), 'Present', ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, subject);
            return ps.executeUpdate() > 0;
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    public boolean isAttendanceMarkedToday(String studentId, String subject) {
        String sql = "SELECT * FROM attendance WHERE student_id = ? AND attendance_date = CURDATE() AND subject = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, subject);
            ResultSet rs = ps.executeQuery();
            return rs.next();
        } catch (Exception e) { 
            e.printStackTrace(); 
            return false; 
        }
    }

    public List<Attendance> getAttendanceByStudentAndSubject(String studentId, String subject) {
        List<Attendance> list = new ArrayList<>();
        String sql = "SELECT id, student_id, attendance_date, attendance_time, status, subject FROM attendance WHERE student_id = ? AND subject = ? ORDER BY attendance_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, subject);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Attendance a = new Attendance();
                a.setId(rs.getInt("id"));
                a.setStudentId(rs.getString("student_id"));
                a.setDate(rs.getDate("attendance_date"));
                a.setTime(rs.getTime("attendance_time"));
                a.setStatus(rs.getString("status"));
                a.setSubject(rs.getString("subject"));
                list.add(a);
            }
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return list;
    }

    public int getAttendanceCountByStudentAndSubject(String studentId, String subject) {
        String sql = "SELECT COUNT(*) FROM attendance WHERE student_id = ? AND subject = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, subject);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) { 
            e.printStackTrace(); 
        }
        return 0;
    }
    public int getTodayAttendanceCount() {
        String sql = "SELECT COUNT(*) FROM attendance WHERE attendance_date = CURDATE()";
        try (Connection conn = DBConnection.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}