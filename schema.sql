CREATE DATABASE IF NOT EXISTS course_registration;
USE course_registration;

DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS student_phones;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS instructors;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
dept_id INT AUTO_INCREMENT PRIMARY KEY,
dept_name VARCHAR(100) NOT NULL UNIQUE,
building VARCHAR(50) NOT NULL
);
CREATE TABLE instructors (
    instructor_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name      VARCHAR(100) NOT NULL,
    dept_id        INT NOT NULL,
    CONSTRAINT fk_instructors_dept
        FOREIGN KEY (dept_id) REFERENCES departments (dept_id)
);
CREATE TABLE students (
    student_id  VARCHAR(10)  PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE student_phones (
    student_id  VARCHAR(10) NOT NULL,
    phone       VARCHAR(20) NOT NULL,
    PRIMARY KEY (student_id, phone),
    CONSTRAINT fk_phones_student
        FOREIGN KEY (student_id) REFERENCES students (student_id)
        ON DELETE CASCADE
);

CREATE TABLE courses (
    course_code    VARCHAR(10)  PRIMARY KEY,
    title          VARCHAR(150) NOT NULL,
    credits        INT NOT NULL,
    dept_id        INT NOT NULL,
    instructor_id  INT NOT NULL,
    CONSTRAINT chk_courses_credits CHECK (credits BETWEEN 1 AND 6),
    CONSTRAINT fk_courses_dept
        FOREIGN KEY (dept_id) REFERENCES departments (dept_id),
    CONSTRAINT fk_courses_instructor
        FOREIGN KEY (instructor_id) REFERENCES instructors (instructor_id)
);
CREATE TABLE enrollments (
    student_id   VARCHAR(10) NOT NULL,
    course_code  VARCHAR(10) NOT NULL,
    semester     VARCHAR(20) NOT NULL,
    grade        DECIMAL(5,2),
    PRIMARY KEY (student_id, course_code, semester),
    CONSTRAINT chk_enrollments_grade CHECK (grade IS NULL OR grade BETWEEN 0 AND 100),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students (student_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_enrollments_course
        FOREIGN KEY (course_code) REFERENCES courses (course_code)
);
