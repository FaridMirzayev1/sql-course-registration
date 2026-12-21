USE course_registration;

-- Q1: Bütün tələbələri ada görə sıralayın (A → Z).
SELECT student_id, full_name, email
FROM students
ORDER BY full_name ASC;

-- Q2: Krediti 4 və daha çox olan bütün kursları göstərin.
SELECT course_code, title, credits, dept_id, instructor_id
FROM courses
WHERE credits >= 4
ORDER BY credits DESC, course_code ASC;

-- Q3: Adı verilmiş hərflə başlayan tələbələri tapın (LIKE istifadə edin).
SELECT student_id, full_name, email
FROM students
WHERE full_name LIKE 'N%';

-- Q4: Hər qeydiyyatı tələbənin adı, kursun adı, semestr və qiymətlə birlikdə göstərin (JOIN).
SELECT
    s.full_name AS student_name,
    c.title AS course_title,
    e.semester,
    e.grade
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses c ON c.course_code = e.course_code
ORDER BY e.semester, s.full_name, c.title;

-- Q5: Hər kursu müəllimin adı və fakültənin adı ilə birlikdə göstərin.
SELECT
    c.course_code,
    c.title AS course_title,
    i.full_name AS instructor_name,
    d.dept_name AS department_name
FROM courses c
JOIN instructors i ON i.instructor_id = c.instructor_id
JOIN departments d ON d.dept_id = c.dept_id
ORDER BY c.course_code;

-- Q6: Hər kursdakı tələbələrin sayını göstərin, 0 tələbəsi olan kurslar da daxil olmaqla (LEFT JOIN + GROUP BY).
SELECT
    c.course_code,
    c.title AS course_title,
    COUNT(e.student_id) AS student_count
FROM courses c
LEFT JOIN enrollments e ON e.course_code = c.course_code
GROUP BY c.course_code, c.title
ORDER BY student_count ASC, c.course_code;

-- Q7: Hər kursun orta qiymətini göstərin, yalnız ən azı 3 tələbəsi olan kurslar üçün (HAVING).
SELECT
    c.course_code,
    c.title AS course_title,
    COUNT(e.student_id) AS student_count,
    ROUND(AVG(e.grade), 2) AS avg_grade
FROM courses c
JOIN enrollments e ON e.course_code = c.course_code
GROUP BY c.course_code, c.title
HAVING COUNT(e.student_id) >= 3
ORDER BY avg_grade DESC;

-- Q8: Payız 2026 semestrində 3-dən çox kurs götürən tələbələri tapın.
SELECT
    s.student_id,
    s.full_name,
    COUNT(*) AS course_count
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
WHERE e.semester = 'Payız 2026'
GROUP BY s.student_id, s.full_name
HAVING COUNT(*) > 3
ORDER BY course_count DESC, s.full_name;

-- Q9: Orta qiyməti bütün tələbələrin orta qiymətindən yüksək olan tələbələri tapın (alt sorğu).
SELECT
    s.student_id,
    s.full_name,
    ROUND(AVG(e.grade), 2) AS student_avg_grade
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
WHERE e.grade IS NOT NULL
GROUP BY s.student_id, s.full_name
HAVING AVG(e.grade) > (
    SELECT AVG(grade)
    FROM enrollments
    WHERE grade IS NOT NULL
)
ORDER BY student_avg_grade DESC;

-- Q10: Hər tələbənin Payız 2026 semestrində götürdüyü ümumi krediti çoxdan aza doğru göstərin.
SELECT
    s.student_id,
    s.full_name,
    SUM(c.credits) AS total_credits
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses c ON c.course_code = e.course_code
WHERE e.semester = 'Payız 2026'
GROUP BY s.student_id, s.full_name
ORDER BY total_credits DESC, s.full_name;

-- Q11: UPDATE: qiymət səhv daxil edilib — bir tələbənin bir kursdakı qiymətini dəyişin.
UPDATE enrollments
SET grade = 94.00
WHERE student_id = 'U2601'
  AND course_code = 'INF102'
  AND semester = 'Payız 2026';

-- Q12: DELETE: tələbə kursdan çıxır — həmin bir qeydiyyatı silin.
DELETE FROM enrollments
WHERE student_id = 'U2604'
  AND course_code = 'IND210'
  AND semester = 'Yaz 2026';