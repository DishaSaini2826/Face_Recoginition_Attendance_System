package com.attendance.model;

import java.sql.Date;
import java.sql.Time;

public class Attendance {
    private int id;
    private String studentId;
    private Date date;
    private Time time;
    private String status;
    private String subject;  // new field

    // Constructors
    public Attendance() {}

    // Getters and setters
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }
    public Date getDate() { return date; }
    public void setDate(Date date) { this.date = date; }
    public Time getTime() { return time; }
    public void setTime(Time time) { this.time = time; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getSubject() { return subject; }
    public void setSubject(String subject) { this.subject = subject; }
}