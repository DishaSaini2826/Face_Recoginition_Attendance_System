package com.attendance.dao;

import com.attendance.model.ContactMessage;
import java.sql.Connection;
import java.sql.PreparedStatement;

public class ContactDAO {
    public void saveMessage(ContactMessage msg) {
        String sql = "INSERT INTO contact_message (student_id, name, class, email, message) VALUES (?,?,?,?,?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, msg.getStudentId());
            ps.setString(2, msg.getName());
            ps.setString(3, msg.getClassName());
            ps.setString(4, msg.getEmail());
            ps.setString(5, msg.getMessage());
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}