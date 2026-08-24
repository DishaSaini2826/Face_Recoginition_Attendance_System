package com.attendance.model;

public class Student {
    private String studentId;
    private String name;
    private String password;
    private String imagePath;
    private String email;
    private String className;  // BBA, BCA, MBA, MCA
    private String semester;

    public Student() {}
    public Student(String studentId, String name, String password, String imagePath, String email, String className, String semester) {
        this.studentId = studentId;
        this.name = name;
        this.password = password;
        this.imagePath = imagePath;
        this.email = email;
        this.className = className;
        this.semester = semester;
    }
    // Getters and setters
    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }
    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getClassName() { return className; }
    public void setClassName(String className) { this.className = className; }
    public String getSemester() { return semester; }
    public void setSemester(String semester) { this.semester = semester; }
}