-- =====================================================================
--  Campus Connect | Database setup and sample data
-- =====================================================================
--
--  HOW TO USE THIS FILE
--
--  First time:     phpMyAdmin -> Import -> choose database.sql -> Go
--  After editing:  save this file and import it again the same way.
--                  Existing rows are UPDATED (never duplicated), and
--                  marks that teachers entered in the portal are kept.
--
--  WHERE TO EDIT
--    Section 2  Subjects   (name, full marks, pass marks)
--    Section 3  Students   (ID, name, class, section, password)
--    Section 4  Teachers   (ID, name, department, password)
--    Section 5  Results    (one block per student, just type the marks)
--
--  GRADES ARE AUTOMATIC
--    Section 6 recalculates every grade from the marks on each import,
--    so you only ever type marks. Scale: A+ 80+, A 70+, B+ 60+, B 50+,
--    C 40+, D 33+, F below 33 or below the subject's pass marks.
--
--  DELETING
--    Removing a line from this file does NOT delete it from the
--    database. Use the ready-made queries in Section 7 instead.
--
--  START COMPLETELY FRESH (optional)
--    Remove the "-- " in front of the DROP line below, then import.
--    WARNING: this erases everything, including marks entered by teachers.
-- =====================================================================

-- DROP DATABASE IF EXISTS student_portal;

CREATE DATABASE IF NOT EXISTS student_portal CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE student_portal;


-- =====================================================================
--  SECTION 1: TABLES  (no need to edit)
-- =====================================================================

CREATE TABLE IF NOT EXISTS students (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    student_id  VARCHAR(20)  UNIQUE NOT NULL,
    full_name   VARCHAR(100) NOT NULL,
    class       VARCHAR(20)  NOT NULL,
    section     VARCHAR(5)   NOT NULL,
    password    VARCHAR(255) NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS subjects (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    subject_name  VARCHAR(100) NOT NULL,
    subject_code  VARCHAR(20)  UNIQUE NOT NULL,
    full_marks    INT NOT NULL DEFAULT 100,
    pass_marks    INT NOT NULL DEFAULT 33
);

CREATE TABLE IF NOT EXISTS teachers (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    teacher_id  VARCHAR(20)  UNIQUE NOT NULL,
    full_name   VARCHAR(100) NOT NULL,
    department  VARCHAR(100) NOT NULL,
    password    VARCHAR(255) NOT NULL,
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- One row per student + subject + exam year (no duplicates allowed)
CREATE TABLE IF NOT EXISTS exam_results (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    student_id      VARCHAR(20) NOT NULL,
    subject_code    VARCHAR(20) NOT NULL,
    exam_year       YEAR NOT NULL,
    marks_obtained  INT NOT NULL,
    grade           CHAR(2),
    UNIQUE KEY unique_result (student_id, subject_code, exam_year),
    FOREIGN KEY (student_id)   REFERENCES students(student_id),
    FOREIGN KEY (subject_code) REFERENCES subjects(subject_code)
);


-- =====================================================================
--  SECTION 2: SUBJECTS
--  To add a subject, add a line. Separate lines with commas; the last
--  line has no comma.
-- =====================================================================

INSERT INTO subjects (subject_code, subject_name, full_marks, pass_marks) VALUES
  ('MATH101',  'Mathematics',        100, 33),
  ('ENG101',   'English Language',   100, 33),
  ('PHY101',   'Physics',            100, 33),
  ('CHEM101',  'Chemistry',          100, 33),
  ('BIO101',   'Biology',            100, 33),
  ('CS101',    'Computer Science',   100, 33),
  ('HIST101',  'History',            100, 33),
  ('GEO101',   'Geography',          100, 33)
ON DUPLICATE KEY UPDATE
    subject_name = VALUES(subject_name),
    full_marks   = VALUES(full_marks),
    pass_marks   = VALUES(pass_marks);


-- =====================================================================
--  SECTION 3: STUDENTS
--  Columns: student ID, full name, class, section, password
-- =====================================================================

INSERT INTO students (student_id, full_name, class, section, password) VALUES
  ('STU001', 'Ayesha Rahman',    'Class 10', 'A', 'pass1234'),
  ('STU002', 'Fahim Hossain',    'Class 10', 'B', 'pass1234'),
  ('STU003', 'Nadia Islam',      'Class 10', 'A', 'pass1234'),
  ('STU004', 'Tariq Mahmud',     'Class 10', 'C', 'pass1234'),
  ('STU005', 'Sadia Chowdhury',  'Class 10', 'B', 'pass1234'),
  ('STU006', 'Kamal Hasan',      'Class 10', 'C', 'pass1234'),
  ('STU007', 'Rina Akter',       'Class 10', 'A', 'pass1234'),
  ('STU008', 'Imran Khan',       'Class 10', 'B', 'pass1234'),
  ('STU009', 'Mehjabin Nusrat',  'Class 10', 'C', 'pass1234'),
  ('STU010', 'Arif Hossain',     'Class 10', 'A', 'pass1234'),
  ('STU011', 'Tania Sultana',    'Class 10', 'B', 'pass1234'),
  ('STU012', 'Rakib Uddin',      'Class 10', 'C', 'pass1234'),
  ('STU013', 'Sumaiya Yasmin',   'Class 10', 'A', 'pass1234'),
  ('STU014', 'Jalal Miah',       'Class 10', 'B', 'pass1234'),
  ('STU015', 'Farhana Begum',    'Class 10', 'C', 'pass1234'),
  ('STU016', 'Shafiqul Alam',    'Class 10', 'A', 'pass1234'),
  ('STU017', 'Nusrat Jahan',     'Class 10', 'B', 'pass1234'),
  ('STU018', 'Hasan Tariq',      'Class 10', 'C', 'pass1234'),
  ('STU019', 'Mithila Faruq',    'Class 10', 'A', 'pass1234'),
  ('STU020', 'Zahidul Islam',    'Class 10', 'B', 'pass1234')
ON DUPLICATE KEY UPDATE
    full_name = VALUES(full_name),
    class     = VALUES(class),
    section   = VALUES(section),
    password  = VALUES(password);


-- =====================================================================
--  SECTION 4: TEACHERS
--  Columns: teacher ID, full name, department, password
-- =====================================================================

INSERT INTO teachers (teacher_id, full_name, department, password) VALUES
  ('TCH001', 'Mr. Abdul Karim',   'Science & Math',   'teach1234'),
  ('TCH002', 'Ms. Fatema Begum',  'Humanities',       'teach1234'),
  ('TCH003', 'Mr. Rahim Hasan',   'Computer Science', 'teach1234'),
  ('TEA001', 'Prof. John Doe',    'General',          'pass1234'),
  ('TEA002', 'Dr.Syed Arif',      'General',          'pass1234'),
  ('TEA003', 'Mrs.Sabira',        'General',          'pass1234'),
  ('TEA004', 'Mr.Antor',          'General',          'pass1234'),
  ('TEA005', 'Mr.Minhaz',         'General',          'pass1234')
ON DUPLICATE KEY UPDATE
    full_name  = VALUES(full_name),
    department = VALUES(department),
    password   = VALUES(password);


-- =====================================================================
--  SECTION 5: RESULTS
--  One block per student. Change a number, save, import again.
--  Columns: student ID, subject code, exam year, marks obtained
--
--  To add a NEW student: add them in Section 3 first, then copy the
--  template at the end of this section.
-- =====================================================================

-- STU001  Ayesha Rahman  (Class 10, Section A)  Top performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU001', 'MATH101',  2024,  88),
  ('STU001', 'ENG101',   2024,  76),
  ('STU001', 'PHY101',   2024,  91),
  ('STU001', 'CHEM101',  2024,  83),
  ('STU001', 'BIO101',   2024,  79),
  ('STU001', 'CS101',    2024,  95),
  ('STU001', 'HIST101',  2024,  70),
  ('STU001', 'GEO101',   2024,  74)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU002  Fahim Hossain  (Class 10, Section B)  Average performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU002', 'MATH101',  2024,  55),
  ('STU002', 'ENG101',   2024,  62),
  ('STU002', 'PHY101',   2024,  48),
  ('STU002', 'CHEM101',  2024,  59),
  ('STU002', 'BIO101',   2024,  71),
  ('STU002', 'CS101',    2024,  80),
  ('STU002', 'HIST101',  2024,  66),
  ('STU002', 'GEO101',   2024,  53)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU003  Nadia Islam  (Class 10, Section A)  Failed Mathematics
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU003', 'MATH101',  2024,  30),
  ('STU003', 'ENG101',   2024,  45),
  ('STU003', 'PHY101',   2024,  38),
  ('STU003', 'CHEM101',  2024,  50),
  ('STU003', 'BIO101',   2024,  60),
  ('STU003', 'CS101',    2024,  55),
  ('STU003', 'HIST101',  2024,  40),
  ('STU003', 'GEO101',   2024,  35)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU004  Tariq Mahmud  (Class 10, Section C)  Average Performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU004', 'MATH101',  2024,  65),
  ('STU004', 'ENG101',   2024,  72),
  ('STU004', 'PHY101',   2024,  68),
  ('STU004', 'CHEM101',  2024,  60),
  ('STU004', 'BIO101',   2024,  75),
  ('STU004', 'CS101',    2024,  82),
  ('STU004', 'HIST101',  2024,  55),
  ('STU004', 'GEO101',   2024,  58)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU005  Sadia Chowdhury  (Class 10, Section B)  Top Performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU005', 'MATH101',  2024,  92),
  ('STU005', 'ENG101',   2024,  88),
  ('STU005', 'PHY101',   2024,  95),
  ('STU005', 'CHEM101',  2024,  89),
  ('STU005', 'BIO101',   2024,  90),
  ('STU005', 'CS101',    2024,  98),
  ('STU005', 'HIST101',  2024,  85),
  ('STU005', 'GEO101',   2024,  87)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU006  Kamal Hasan  (Class 10, Section C)  Struggling/Mixed Fails
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU006', 'MATH101',  2024,  25),
  ('STU006', 'ENG101',   2024,  40),
  ('STU006', 'PHY101',   2024,  32),
  ('STU006', 'CHEM101',  2024,  45),
  ('STU006', 'BIO101',   2024,  50),
  ('STU006', 'CS101',    2024,  55),
  ('STU006', 'HIST101',  2024,  38),
  ('STU006', 'GEO101',   2024,  42)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU007  Rina Akter  (Class 10, Section A)  Strong in Arts, Weak in Sciences
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU007', 'MATH101',  2024,  45),
  ('STU007', 'ENG101',   2024,  85),
  ('STU007', 'PHY101',   2024,  48),
  ('STU007', 'CHEM101',  2024,  52),
  ('STU007', 'BIO101',   2024,  60),
  ('STU007', 'CS101',    2024,  65),
  ('STU007', 'HIST101',  2024,  88),
  ('STU007', 'GEO101',   2024,  90)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU008  Imran Khan  (Class 10, Section B)  Borderline Passes
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU008', 'MATH101',  2024,  40),
  ('STU008', 'ENG101',   2024,  45),
  ('STU008', 'PHY101',   2024,  35),
  ('STU008', 'CHEM101',  2024,  42),
  ('STU008', 'BIO101',   2024,  55),
  ('STU008', 'CS101',    2024,  60),
  ('STU008', 'HIST101',  2024,  38),
  ('STU008', 'GEO101',   2024,  47)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU009  Mehjabin Nusrat  (Class 10, Section C)  Consistent Performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU009', 'MATH101',  2024,  81),
  ('STU009', 'ENG101',   2024,  80),
  ('STU009', 'PHY101',   2024,  85),
  ('STU009', 'CHEM101',  2024,  82),
  ('STU009', 'BIO101',   2024,  88),
  ('STU009', 'CS101',    2024,  91),
  ('STU009', 'HIST101',  2024,  84),
  ('STU009', 'GEO101',   2024,  86)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU010  Arif Hossain  (Class 10, Section A)  Failed Sciences
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU010', 'MATH101',  2024,  55),
  ('STU010', 'ENG101',   2024,  60),
  ('STU010', 'PHY101',   2024,  28),
  ('STU010', 'CHEM101',  2024,  30),
  ('STU010', 'BIO101',   2024,  25),
  ('STU010', 'CS101',    2024,  65),
  ('STU010', 'HIST101',  2024,  55),
  ('STU010', 'GEO101',   2024,  60)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU011  Tania Sultana  (Class 10, Section B)  Good Performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU011', 'MATH101',  2024,  68),
  ('STU011', 'ENG101',   2024,  75),
  ('STU011', 'PHY101',   2024,  70),
  ('STU011', 'CHEM101',  2024,  72),
  ('STU011', 'BIO101',   2024,  65),
  ('STU011', 'CS101',    2024,  78),
  ('STU011', 'HIST101',  2024,  80),
  ('STU011', 'GEO101',   2024,  82)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU012  Rakib Uddin  (Class 10, Section C)  Below Average
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU012', 'MATH101',  2024,  35),
  ('STU012', 'ENG101',   2024,  42),
  ('STU012', 'PHY101',   2024,  38),
  ('STU012', 'CHEM101',  2024,  40),
  ('STU012', 'BIO101',   2024,  45),
  ('STU012', 'CS101',    2024,  50),
  ('STU012', 'HIST101',  2024,  33),
  ('STU012', 'GEO101',   2024,  36)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU013  Sumaiya Yasmin  (Class 10, Section A)  High Achiever
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU013', 'MATH101',  2024,  88),
  ('STU013', 'ENG101',   2024,  90),
  ('STU013', 'PHY101',   2024,  85),
  ('STU013', 'CHEM101',  2024,  92),
  ('STU013', 'BIO101',   2024,  87),
  ('STU013', 'CS101',    2024,  95),
  ('STU013', 'HIST101',  2024,  80),
  ('STU013', 'GEO101',   2024,  84)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU014  Jalal Miah  (Class 10, Section B)  Mostly Fails
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU014', 'MATH101',  2024,  15),
  ('STU014', 'ENG101',   2024,  22),
  ('STU014', 'PHY101',   2024,  18),
  ('STU014', 'CHEM101',  2024,  25),
  ('STU014', 'BIO101',   2024,  30),
  ('STU014', 'CS101',    2024,  35),
  ('STU014', 'HIST101',  2024,  20),
  ('STU014', 'GEO101',   2024,  28)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU015  Farhana Begum  (Class 10, Section C)  Solid A/B+ Student
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU015', 'MATH101',  2024,  70),
  ('STU015', 'ENG101',   2024,  65),
  ('STU015', 'PHY101',   2024,  72),
  ('STU015', 'CHEM101',  2024,  68),
  ('STU015', 'BIO101',   2024,  75),
  ('STU015', 'CS101',    2024,  80),
  ('STU015', 'HIST101',  2024,  74),
  ('STU015', 'GEO101',   2024,  69)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU016  Shafiqul Alam  (Class 10, Section A)  Average
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU016', 'MATH101',  2024,  50),
  ('STU016', 'ENG101',   2024,  45),
  ('STU016', 'PHY101',   2024,  55),
  ('STU016', 'CHEM101',  2024,  52),
  ('STU016', 'BIO101',   2024,  48),
  ('STU016', 'CS101',    2024,  60),
  ('STU016', 'HIST101',  2024,  58),
  ('STU016', 'GEO101',   2024,  50)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU017  Nusrat Jahan  (Class 10, Section B)  Highest Marks
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU017', 'MATH101',  2024,  98),
  ('STU017', 'ENG101',   2024,  92),
  ('STU017', 'PHY101',   2024,  96),
  ('STU017', 'CHEM101',  2024,  94),
  ('STU017', 'BIO101',   2024,  95),
  ('STU017', 'CS101',    2024,  99),
  ('STU017', 'HIST101',  2024,  91),
  ('STU017', 'GEO101',   2024,  93)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU018  Hasan Tariq  (Class 10, Section C)  Struggling/Pass
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU018', 'MATH101',  2024,  42),
  ('STU018', 'ENG101',   2024,  38),
  ('STU018', 'PHY101',   2024,  40),
  ('STU018', 'CHEM101',  2024,  35),
  ('STU018', 'BIO101',   2024,  45),
  ('STU018', 'CS101',    2024,  50),
  ('STU018', 'HIST101',  2024,  36),
  ('STU018', 'GEO101',   2024,  40)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU019  Mithila Faruq  (Class 10, Section A)  Good Performer
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU019', 'MATH101',  2024,  82),
  ('STU019', 'ENG101',   2024,  78),
  ('STU019', 'PHY101',   2024,  80),
  ('STU019', 'CHEM101',  2024,  85),
  ('STU019', 'BIO101',   2024,  75),
  ('STU019', 'CS101',    2024,  88),
  ('STU019', 'HIST101',  2024,  82),
  ('STU019', 'GEO101',   2024,  79)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- STU020  Zahidul Islam  (Class 10, Section B)  Average/Consistent
INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
  ('STU020', 'MATH101',  2024,  60),
  ('STU020', 'ENG101',   2024,  55),
  ('STU020', 'PHY101',   2024,  62),
  ('STU020', 'CHEM101',  2024,  58),
  ('STU020', 'BIO101',   2024,  65),
  ('STU020', 'CS101',    2024,  70),
  ('STU020', 'HIST101',  2024,  60),
  ('STU020', 'GEO101',   2024,  55)
ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);

-- ---- TEMPLATE FOR A NEW STUDENT ------------------------------------
-- 1. Add the student to Section 3 (e.g. 'STU021').
-- 2. Copy the lines below, remove the "-- " at the start of each line,
--    and replace STU021 and the 0s with real values.
--
-- INSERT INTO exam_results (student_id, subject_code, exam_year, marks_obtained) VALUES
--   ('STU021', 'MATH101',  2026,   0),
--   ('STU021', 'ENG101',   2026,   0),
--   ('STU021', 'PHY101',   2026,   0),
--   ('STU021', 'CHEM101',  2026,   0),
--   ('STU021', 'BIO101',   2026,   0),
--   ('STU021', 'CS101',    2026,   0),
--   ('STU021', 'HIST101',  2026,   0),
--   ('STU021', 'GEO101',   2026,   0)
-- ON DUPLICATE KEY UPDATE marks_obtained = VALUES(marks_obtained);


-- =====================================================================
--  SECTION 6: AUTOMATIC GRADES  (no need to edit)
--  Recalculates every grade from the marks and the subject's full and
--  pass marks. Runs on every import.
-- =====================================================================

UPDATE exam_results r
JOIN subjects s ON s.subject_code = r.subject_code
SET r.grade = CASE
    WHEN r.marks_obtained <  s.pass_marks                    THEN 'F'
    WHEN r.marks_obtained * 100 / s.full_marks >= 80         THEN 'A+'
    WHEN r.marks_obtained * 100 / s.full_marks >= 70         THEN 'A'
    WHEN r.marks_obtained * 100 / s.full_marks >= 60         THEN 'B+'
    WHEN r.marks_obtained * 100 / s.full_marks >= 50         THEN 'B'
    WHEN r.marks_obtained * 100 / s.full_marks >= 40         THEN 'C'
    WHEN r.marks_obtained * 100 / s.full_marks >= 33         THEN 'D'
    ELSE 'F'
END;


-- =====================================================================
--  SECTION 7: HANDY QUERIES
--  These do NOT run on import. To use one: phpMyAdmin -> student_portal
--  -> SQL tab, paste the query without the "-- ", change the values, Go.
-- =====================================================================

-- See one student's results:
-- SELECT r.subject_code, s.subject_name, r.exam_year, r.marks_obtained, r.grade
-- FROM exam_results r JOIN subjects s ON s.subject_code = r.subject_code
-- WHERE r.student_id = 'STU001' ORDER BY r.exam_year, s.subject_name;

-- Change one mark (then run the Section 6 query to refresh the grade):
-- UPDATE exam_results SET marks_obtained = 75
-- WHERE student_id = 'STU001' AND subject_code = 'MATH101' AND exam_year = 2024;

-- Delete one result:
-- DELETE FROM exam_results
-- WHERE student_id = 'STU001' AND subject_code = 'MATH101' AND exam_year = 2024;

-- Delete a student completely (results first, then the student):
-- DELETE FROM exam_results WHERE student_id = 'STU021';
-- DELETE FROM students     WHERE student_id = 'STU021';

-- Change a password:
-- UPDATE students SET password = 'newpass123' WHERE student_id = 'STU001';
-- UPDATE teachers SET password = 'newpass123' WHERE teacher_id = 'TCH001';

-- Students who failed at least one subject:
-- SELECT DISTINCT st.student_id, st.full_name
-- FROM exam_results r
-- JOIN subjects s  ON s.subject_code = r.subject_code
-- JOIN students st ON st.student_id  = r.student_id
-- WHERE r.marks_obtained < s.pass_marks;

-- Class ranking by percentage:
-- SELECT st.student_id, st.full_name,
--        SUM(r.marks_obtained) AS total,
--        ROUND(SUM(r.marks_obtained) * 100 / SUM(s.full_marks), 2) AS percentage
-- FROM exam_results r
-- JOIN subjects s  ON s.subject_code = r.subject_code
-- JOIN students st ON st.student_id  = r.student_id
-- GROUP BY st.student_id, st.full_name
-- ORDER BY percentage DESC;
