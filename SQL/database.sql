-- 1. Create and use database
DROP DATABASE IF EXISTS attendance_system;
CREATE DATABASE attendance_system;
USE attendance_system;

--  Student table
CREATE TABLE student (
    student_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,departmentstudents
    password VARCHAR(100) NOT NULL,
    image_path VARCHAR(255) NOT NULL,
    email VARCHAR(100),
    class VARCHAR(20) COMMENT 'BBA, BCA, MBA, MCA'
);

--  Teacher table
CREATE TABLE teacher (
    teacher_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    password VARCHAR(100) NOT NULL,
    subject_taught VARCHAR(50),
    assigned_class VARCHAR(20)
);

-- Attendance table
CREATE TABLE attendance (
    id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20),
    attendance_date DATE NOT NULL,
    attendance_time TIME NOT NULL,
    status VARCHAR(20) DEFAULT 'Present',
    subject VARCHAR(50),
    FOREIGN KEY (student_id) REFERENCES student(student_id) ON DELETE CASCADE
);

-- Contact messages table
CREATE TABLE contact_message (
    id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(20),
    name VARCHAR(100) NOT NULL,
    class VARCHAR(20),
    email VARCHAR(100) NOT NULL,
    message TEXT NOT NULL,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE subject_master (
    id INT PRIMARY KEY AUTO_INCREMENT,
    class_name VARCHAR(10) NOT NULL,
    semester VARCHAR(10) NOT NULL,
    subject_name VARCHAR(100) NOT NULL,
    UNIQUE KEY (class_name, semester, subject_name)
);

-- BCA Sem1
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem1', 'Intro to Computer & IT'),
('BCA', 'Sem1', 'Programming in C'),
('BCA', 'Sem1', 'Communication Skill'),
('BCA', 'Sem1', 'Maths');

-- BCA Sem2
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem2', 'Digital Design'),
('BCA', 'Sem2', 'Data Structure'),
('BCA', 'Sem2', 'DBMS'),
('BCA', 'Sem2', 'Communication Skills'),
('BCA', 'Sem2', 'Maths');

-- BCA Sem3
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem3', 'CSA'),
('BCA', 'Sem3', 'C++'),
('BCA', 'Sem3', 'Operating System'),
('BCA', 'Sem3', 'Web Technology'),
('BCA', 'Sem3', 'EVS');

-- BCA Sem4
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem4', 'Networking'),
('BCA', 'Sem4', 'Programming Language'),
('BCA', 'Sem4', 'RDMS'),
('BCA', 'Sem4', 'Software Engineering'),
('BCA', 'Sem4', 'Core Java');

-- BCA Sem5
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem5', 'Principle of Management'),
('BCA', 'Sem5', 'Advance Java'),
('BCA', 'Sem5', 'Software Project Management'),
('BCA', 'Sem5', 'Minor Project'),
('BCA', 'Sem5', 'Cloud Computing'),
('BCA', 'Sem5', 'Cyber Security');

-- BCA Sem6 (you may add later, or keep as needed)
INSERT INTO subject_master (class_name, semester, subject_name) VALUES
('BCA', 'Sem6', 'Data Science'),
('BCA', 'Sem6', 'Major Project'),
('BCA', 'Sem6', 'Python');

SELECT * FROM student;
SELECT * FROM teacher;
SELECT * FROM subject;
SELECT * FROM attendance;
SELECT * FROM contact_message;

UPDATE attendance SET subject = 'Python' WHERE subject IS NULL AND id > 0;

-- Add semester column to student table
ALTER TABLE student ADD COLUMN semester VARCHAR(10);

-- Add assigned_semester column to teacher table
ALTER TABLE teacher ADD COLUMN assigned_semester VARCHAR(10);

SELECT COUNT(*) FROM attendance WHERE DATE(attendance_date) = CURDATE();

DELETE FROM attendance WHERE student_id = '23349';
