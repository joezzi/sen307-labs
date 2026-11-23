-- =========================================================
-- VUA-SEN307 Lab 6: Aggregate Functions, Grouping and Subqueries
-- Database: sen307_vugsen2412377
-- Name: Student User
-- Matric: VUG/SEN/24/12377
-- =========================================================

USE sen307_vugsen2412377;

-- Task 1: Count students enrolled in each course (including 0)
-- Explanation: Uses a LEFT JOIN from Course to Enrolment so empty courses still appear, and COUNT(e.student_id) counts non-NULL student_id matches per course (returning 0 rather than 1 for unmatched rows because COUNT(column) ignores NULLs).
SELECT c.course_code, c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_code, c.course_title
ORDER BY total_students DESC;

-- Task 2: Courses with more than N students using HAVING
-- Explanation: Filters grouped courses after aggregation using HAVING COUNT(e.student_id) > N, tested across thresholds of 3, 5, and 7.

-- Threshold > 3
SELECT c.course_code, c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_code, c.course_title
HAVING COUNT(e.student_id) > 3
ORDER BY total_students DESC;

-- Threshold > 5
SELECT c.course_code, c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_code, c.course_title
HAVING COUNT(e.student_id) > 5
ORDER BY total_students DESC;

-- Threshold > 7
SELECT c.course_code, c.course_title, COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrolment e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_code, c.course_title
HAVING COUNT(e.student_id) > 7
ORDER BY total_students DESC;

-- Task 3: Average number of courses taken per student
-- Explanation: Counts enrolments per student using a LEFT JOIN (so students with 0 courses count as 0) in a derived table, then averages those counts rounded to 2 decimal places.
SELECT ROUND(AVG(course_count), 2) AS avg_courses_per_student
FROM (
    SELECT s.student_id, COUNT(e.course_id) AS course_count
    FROM Student s
    LEFT JOIN Enrolment e ON s.student_id = e.student_id
    GROUP BY s.student_id
) AS per_student;

-- Task 4: Students not enrolled in any course (non-correlated subquery)
-- Explanation: Uses a non-correlated subquery with NOT IN to return students whose student_id does not appear in Enrolment. Compared to Week 7 Task 3's LEFT JOIN + IS NULL approach, this directly filters the Student table without joining Enrolment or Course.
SELECT student_id, matric_no, full_name, dept_id
FROM Student
WHERE student_id NOT IN (
    SELECT student_id
    FROM Enrolment
    WHERE student_id IS NOT NULL
)
ORDER BY full_name;

-- Task 5: Student with highest enrolments per department (correlated subquery)
-- Explanation: Uses a correlated subquery referencing outer s.dept_id to find the maximum enrolment count within each student's department, returning the student(s) who match that department maximum (ties included).
SELECT d.dept_name,
       s.full_name,
       (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id) AS courses
FROM Student s
JOIN Department d ON s.dept_id = d.dept_id
WHERE (SELECT COUNT(*) FROM Enrolment e WHERE e.student_id = s.student_id) = (
    SELECT MAX(dept_counts.cnt)
    FROM (
        SELECT s2.dept_id, COUNT(e2.course_id) AS cnt
        FROM Student s2
        LEFT JOIN Enrolment e2 ON s2.student_id = e2.student_id
        GROUP BY s2.student_id, s2.dept_id
    ) AS dept_counts
    WHERE dept_counts.dept_id = s.dept_id
)
ORDER BY d.dept_name, s.full_name;