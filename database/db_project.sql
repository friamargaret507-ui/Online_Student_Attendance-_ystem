-- Online Student Attendance System | MySQL 8.0+ | InnoDB
-- Demo/sample data only. Replace with authorized school data.
DROP DATABASE IF EXISTS online_student_attendance;
CREATE DATABASE online_student_attendance CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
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
  last_name VARCHAR(60) NOT NULL,
  password_hash VARCHAR(255) NULL  -- set with PHP password_hash(); NULL until the first sign-in
) ENGINE=InnoDB;
CREATE TABLE administrators (
  admin_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(40) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE subjects (
  subject_id INT AUTO_INCREMENT PRIMARY KEY,
  subject_code VARCHAR(20) NOT NULL UNIQUE,
  subject_name VARCHAR(100) NOT NULL,
  units TINYINT NOT NULL DEFAULT 3,
  CHECK (units > 0)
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
  attendance_status ENUM('Present','Late','Absent','Excused') NOT NULL,
  remarks VARCHAR(255),
  recorded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_attendance_session_student (session_id,student_id),
  INDEX idx_records_student (student_id),
  INDEX idx_records_status (attendance_status),
  CONSTRAINT fk_record_session_section FOREIGN KEY (session_id,section_id) REFERENCES attendance_sessions(session_id,section_id) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_record_student_section FOREIGN KEY (student_id,section_id) REFERENCES students(student_id,section_id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

