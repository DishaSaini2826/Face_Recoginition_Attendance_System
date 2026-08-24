package com.attendance.model;

public class Teacher {
    private String teacherId;
    private String name;
    private String email;
    private String password;
    private String subjectTaught;
    private String assignedClass;
    private String assignedSemester;

    public Teacher() {}
    public Teacher(String teacherId, String name, String email, String password, String subjectTaught, String assignedClass) {
        this.teacherId = teacherId;
        this.name = name;
        this.email = email;
        this.password = password;
        this.subjectTaught = subjectTaught;
        this.assignedClass = assignedClass;
    }
    // Getters and setters
    public String getTeacherId() { return teacherId; }
    public void setTeacherId(String teacherId) { this.teacherId = teacherId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getSubjectTaught() { return subjectTaught; }
    public void setSubjectTaught(String subjectTaught) { this.subjectTaught = subjectTaught; }
    public String getAssignedClass() { return assignedClass; }
    public void setAssignedClass(String assignedClass) { this.assignedClass = assignedClass; }
    public String getAssignedSemester() { return assignedSemester; }
    public void setAssignedSemester(String assignedSemester) { this.assignedSemester = assignedSemester; }
}