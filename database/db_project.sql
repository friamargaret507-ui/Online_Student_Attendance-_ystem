-- Online Student Attendance System | MySQL 8.0+ | InnoDB
-- Demo/sample data only. Replace with authorized school data.
DROP DATABASE IF EXISTS online_student_attendance;
CREATE DATABASE online_student_attendance CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE online_student_attendance;

CREATE TABLE sections (
  section_id INT AUTO_INCREMENT PRIMARY KEY,
  section_code VARCHAR(10) NOT NULL UNIQUE,
  year_level TINYINT NOT NULL,
  CHECK (year_level BETWEEN 1 AND 4)
) ENGINE=InnoDB;
CREATE TABLE students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  student_number VARCHAR(20) NOT NULL UNIQUE,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL,
  section_id INT NOT NULL,
  UNIQUE KEY uq_student_id_section (student_id,section_id),
  INDEX idx_students_section (section_id),
  CONSTRAINT fk_students_section FOREIGN KEY (section_id) REFERENCES sections(section_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
CREATE TABLE instructors (
  instructor_id INT AUTO_INCREMENT PRIMARY KEY,
  instructor_number VARCHAR(20) NOT NULL UNIQUE,
  first_name VARCHAR(60) NOT NULL,
  last_name VARCHAR(60) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE subjects (
  subject_id INT AUTO_INCREMENT PRIMARY KEY,
  subject_code VARCHAR(20) NOT NULL UNIQUE,
  subject_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE rooms (
  room_id INT AUTO_INCREMENT PRIMARY KEY,
  room_code VARCHAR(20) NOT NULL UNIQUE,
  building VARCHAR(80)
) ENGINE=InnoDB;
CREATE TABLE class_offerings (
  offering_id INT AUTO_INCREMENT PRIMARY KEY,
  section_id INT NOT NULL,
  subject_id INT NOT NULL,
  instructor_id INT NOT NULL,
  school_year VARCHAR(9) NOT NULL,
  semester ENUM('1st','2nd','Summer') NOT NULL,
  UNIQUE KEY uq_offering_identity (section_id,subject_id,instructor_id,school_year,semester),
  UNIQUE KEY uq_offering_id_section (offering_id,section_id),
  INDEX idx_offerings_section_subject (section_id,subject_id),
  CONSTRAINT fk_offering_section FOREIGN KEY (section_id) REFERENCES sections(section_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_offering_subject FOREIGN KEY (subject_id) REFERENCES subjects(subject_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_offering_instructor FOREIGN KEY (instructor_id) REFERENCES instructors(instructor_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;
CREATE TABLE class_schedules (
  schedule_id INT AUTO_INCREMENT PRIMARY KEY,
  offering_id INT NOT NULL,
  room_id INT NOT NULL,
  day_of_week ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  UNIQUE KEY uq_schedule (offering_id,day_of_week,start_time,end_time,room_id),
  UNIQUE KEY uq_schedule_id_offering (schedule_id,offering_id),
  INDEX idx_schedules_room (room_id),
  CONSTRAINT fk_schedule_offering FOREIGN KEY (offering_id) REFERENCES class_offerings(offering_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_schedule_room FOREIGN KEY (room_id) REFERENCES rooms(room_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CHECK (end_time > start_time)
) ENGINE=InnoDB;
CREATE TABLE attendance_sessions (
  session_id INT AUTO_INCREMENT PRIMARY KEY,
  offering_id INT NOT NULL,
  section_id INT NOT NULL,
  schedule_id INT NOT NULL,
  attendance_date DATE NOT NULL,
  UNIQUE KEY uq_session_schedule_date (schedule_id,attendance_date),
  UNIQUE KEY uq_session_id_section (session_id,section_id),
  UNIQUE KEY uq_session_id_offering (session_id,offering_id),
  INDEX idx_sessions_date (attendance_date),
  CONSTRAINT fk_session_offering_section FOREIGN KEY (offering_id,section_id) REFERENCES class_offerings(offering_id,section_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_session_section FOREIGN KEY (section_id) REFERENCES sections(section_id) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_session_schedule_offering FOREIGN KEY (schedule_id,offering_id) REFERENCES class_schedules(schedule_id,offering_id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;
CREATE TABLE attendance_records (
  attendance_id INT AUTO_INCREMENT PRIMARY KEY,
  session_id INT NOT NULL,
  section_id INT NOT NULL,
  student_id INT NOT NULL,
  attendance_status ENUM('Present','Absent','Excused') NOT NULL,
  remarks VARCHAR(255),
  recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_attendance_session_student (session_id,student_id),
  INDEX idx_records_student (student_id),
  INDEX idx_records_status (attendance_status),
  CONSTRAINT fk_record_session_section FOREIGN KEY (session_id,section_id) REFERENCES attendance_sessions(session_id,section_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_record_student_section FOREIGN KEY (student_id,section_id) REFERENCES students(student_id,section_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Seed sections (20 required section codes)
INSERT INTO sections(section_code,year_level) VALUES
('1A',1),('1B',1),('1C',1),('1D',1),('1E',1),
('2A',2),('2B',2),('2C',2),('2D',2),('2E',2),
('3A',3),('3B',3),('3C',3),('3D',3),('3E',3),
('4A',4),('4B',4),('4C',4),('4D',4),('4E',4);
INSERT INTO instructors(instructor_number,first_name,last_name) VALUES
('I-001','Avery','Santos'),('I-002','Jordan','Reyes');
INSERT INTO subjects(subject_code,subject_name) VALUES
('DB101','Database Management'),('WEB201','Web Systems and Technologies');
INSERT INTO rooms(room_code,building) VALUES ('LAB-1','IT Building'),('R-204','Main Building');
INSERT INTO students(student_number,first_name,last_name,section_id) VALUES
('S-1001','Alex','Rivera',(SELECT section_id FROM sections WHERE section_code='3A')),
('S-1002','Casey','Garcia',(SELECT section_id FROM sections WHERE section_code='3A')),
('S-1003','Jamie','Lopez',(SELECT section_id FROM sections WHERE section_code='3A')),
('S-1004','Taylor','Dela Cruz',(SELECT section_id FROM sections WHERE section_code='3B')),
('S-1005','Morgan','Reyes',(SELECT section_id FROM sections WHERE section_code='3B'));
INSERT INTO class_offerings(section_id,subject_id,instructor_id,school_year,semester)
SELECT s.section_id,sub.subject_id,i.instructor_id,'2026-2027','1st'
FROM sections s JOIN subjects sub ON sub.subject_code='DB101' JOIN instructors i ON i.instructor_number='I-001'
WHERE s.section_code IN ('3A','3B');
INSERT INTO class_schedules(offering_id,room_id,day_of_week,start_time,end_time)
SELECT o.offering_id,r.room_id,'Monday','09:00:00','10:30:00'
FROM class_offerings o JOIN rooms r ON r.room_code='LAB-1';
INSERT INTO attendance_sessions(offering_id,section_id,schedule_id,attendance_date)
SELECT o.offering_id,o.section_id,cs.schedule_id,'2026-11-16'
FROM class_offerings o JOIN class_schedules cs ON cs.offering_id=o.offering_id;
INSERT INTO attendance_records(session_id,section_id,student_id,attendance_status,remarks)
SELECT a.session_id,a.section_id,s.student_id,
CASE s.student_number WHEN 'S-1002' THEN 'Absent' ELSE 'Present' END,
CASE s.student_number WHEN 'S-1002' THEN 'Sample absence' ELSE NULL END
FROM attendance_sessions a JOIN students s ON s.section_id=a.section_id;

-- TASK 4 ANALYTICAL QUERIES
-- 1. Attendance list for a specific session (replace session_id)
SELECT st.student_number,st.first_name,st.last_name,ar.attendance_status,ar.remarks
FROM attendance_records ar JOIN students st ON st.student_id=ar.student_id
WHERE ar.session_id=1 ORDER BY st.last_name,st.first_name;
-- 2. Attendance totals per student and subject
SELECT st.student_number,st.first_name,st.last_name,sub.subject_code,sub.subject_name,
SUM(ar.attendance_status='Present') AS present_count,
SUM(ar.attendance_status='Absent') AS absent_count,
SUM(ar.attendance_status='Excused') AS excused_count
FROM attendance_records ar JOIN attendance_sessions se ON se.session_id=ar.session_id
JOIN class_offerings o ON o.offering_id=se.offering_id JOIN subjects sub ON sub.subject_id=o.subject_id
JOIN students st ON st.student_id=ar.student_id
GROUP BY st.student_id,sub.subject_id ORDER BY st.last_name,sub.subject_code;
-- 3. Daily totals by section
SELECT se.attendance_date,sec.section_code,
SUM(ar.attendance_status='Present') AS present_count,
SUM(ar.attendance_status='Absent') AS absent_count,
SUM(ar.attendance_status='Excused') AS excused_count
FROM attendance_sessions se JOIN sections sec ON sec.section_id=se.section_id
LEFT JOIN attendance_records ar ON ar.session_id=se.session_id
GROUP BY se.attendance_date,sec.section_id ORDER BY se.attendance_date,sec.section_code;
-- 4. Students with absences in a selected subject (replace subject_code)
SELECT st.student_number,st.first_name,st.last_name,sub.subject_code,COUNT(*) AS absences
FROM attendance_records ar JOIN attendance_sessions se ON se.session_id=ar.session_id
JOIN class_offerings o ON o.offering_id=se.offering_id JOIN subjects sub ON sub.subject_id=o.subject_id
JOIN students st ON st.student_id=ar.student_id
WHERE ar.attendance_status='Absent' AND sub.subject_code='DB101'
GROUP BY st.student_id,sub.subject_id HAVING COUNT(*)>0 ORDER BY absences DESC;
-- Performance experiment: run EXPLAIN on query 2 before/after optional indexes.
EXPLAIN SELECT st.student_id,sub.subject_id,COUNT(*)
FROM attendance_records ar JOIN attendance_sessions se ON se.session_id=ar.session_id
JOIN class_offerings o ON o.offering_id=se.offering_id JOIN subjects sub ON sub.subject_id=o.subject_id
JOIN students st ON st.student_id=ar.student_id
GROUP BY st.student_id,sub.subject_id;
