# Course Registration Database

Tələbələrin kurslara qeydiyyatı üçün relyasiyalı verilənlər bazası layihəsi.

- **Müəlliflər:** Mirzəyev Fərid, Mammadov Fuad
- **Fənn:** Praktikum: Python ilə data mühəndisliyi
- **DBMS:** MySQL 8

## Məzmun

- [Layihə haqqında](#layihə-haqqında)
- [Repozitoriyanın strukturu](#repozitoriyanın-strukturu)
- [İşə salma](#işə-salma)
- [Verilənlər bazasının sxemi](#verilənlər-bazasının-sxemi)
- [Normallaşdırma](#normallaşdırma)
- [Nümunə məlumatlar](#nümunə-məlumatlar)
- [Sorğular](#sorğular)

## Layihə haqqında

Universitetin Qeydiyyat ofisi tələbə, kurs, fakültə və müəllim məlumatlarını tək bir cədvəldə saxlayırdı. Bu cədvəldə eyni məlumat dəfələrlə təkrarlandığı üçün yeniləmə, əlavə etmə və silmə əməliyyatları ziddiyyətli nəticələrə gətirib çıxarırdı.

Layihənin məqsədi bu cədvəli 3NF-ə qədər normallaşdırmaq, nəticədə alınan sxemi MySQL-də qurmaq, nümunə məlumatlarla doldurmaq və Qeydiyyat ofisinin gündəlik işi üçün lazım olan sorğuları yazmaqdır.

## Repozitoriyanın strukturu

```
sql-course-registration/
├── README.md
├── normalization.pdf
├── er_diagram.png
├── schema.sql
├── data.sql
└── queries.sql
```

| Fayl                | Təsvir                                            |
| ------------------- | ------------------------------------------------- |
| `normalization.pdf` | Anomaliyaların təhlili, 1NF, 2NF və 3NF addımları |
| `er_diagram.png`    | Son dizaynın ER diaqramı                          |
| `schema.sql`        | Bazanın və cədvəllərin yaradılması                |
| `data.sql`          | Nümunə məlumatların daxil edilməsi                |
| `queries.sql`       | Q1-Q12 sorğuları                                  |

## İşə salma

Fayllar aşağıdakı ardıcıllıqla işlədilməlidir:

```
schema.sql  →  data.sql  →  queries.sql
```

1. MySQL Workbench-də bağlantını açın.
2. `File → Open SQL Script` ilə `schema.sql` faylını açıb icra edin (ildırım işarəsi və ya `Ctrl+Shift+Enter`).
3. Eyni qaydada əvvəlcə `data.sql`, sonra `queries.sql` faylını icra edin.

`schema.sql` `course_registration` bazasını özü yaradır, ona görə əvvəlcədən baza hazırlamaq lazım deyil. Fayl cədvəlləri `DROP TABLE IF EXISTS` ilə sildiyi üçün təkrar işlədilə bilər.

`queries.sql` faylındakı Q11 (`UPDATE`) və Q12 (`DELETE`) məlumatları dəyişdirir. İlkin vəziyyətə qayıtmaq üçün `schema.sql` və `data.sql` yenidən işlədilir.

## Verilənlər bazasının sxemi

![ER diaqramı](er_diagram.png)

| Cədvəl           | Sütunlar                                            | Birincili açar                      | Xarici açar                                        |
| ---------------- | --------------------------------------------------- | ----------------------------------- | -------------------------------------------------- |
| `departments`    | dept_id, dept_name, building                        | dept_id                             | -                                                  |
| `instructors`    | instructor_id, full_name, dept_id                   | instructor_id                       | dept_id → departments                              |
| `students`       | student_id, full_name, email                        | student_id                          | -                                                  |
| `student_phones` | student_id, phone                                   | (student_id, phone)                 | student_id → students                              |
| `courses`        | course_code, title, credits, dept_id, instructor_id | course_code                         | dept_id → departments, instructor_id → instructors |
| `enrollments`    | student_id, course_code, semester, grade            | (student_id, course_code, semester) | student_id → students, course_code → courses       |

Əlaqələr:

- `departments` ilə `instructors`: bir-çox
- `departments` ilə `courses`: bir-çox
- `instructors` ilə `courses`: bir-çox
- `students` ilə `student_phones`: bir-çox
- `students` ilə `courses`: çox-çox, `enrollments` birləşdirici cədvəli vasitəsilə

Məhdudiyyətlər:

| Növ                    | Tətbiq olunduğu yer                                                           |
| ---------------------- | ----------------------------------------------------------------------------- |
| `UNIQUE`               | `students.email`, `departments.dept_name`                                     |
| `CHECK`                | `courses.credits` 1 ilə 6 arasında, `enrollments.grade` 0 ilə 100 arasında    |
| `NOT NULL`             | əsas sütunlar; yalnız `grade` boş ola bilər (qiymət hələ qoyulmayıbsa)        |
| Mürəkkəb `PRIMARY KEY` | `enrollments`: eyni tələbə eyni semestrdə eyni kursa iki dəfə yazıla bilməz   |
| `ON DELETE CASCADE`    | `student_phones` və `enrollments`: tələbə silinəndə bağlı sətirlər də silinir |

## Normallaşdırma

Tam təhlil [`normalization.pdf`](normalization.pdf) faylındadır.

| Mərhələ      | Problem                                      | Həll                                                                                              |
| ------------ | -------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Anomaliyalar | Bütün məlumat bir cədvəldə təkrarlanır       | Daxil etmə, yeniləmə və silmə anomaliyalarına nümunələr göstərilib                                |
| 1NF          | `Phones` xanasında bir neçə nömrə            | Telefonlar `student_phones` cədvəlinə çıxarıldı, açar `(StudentID, CourseCode, Semester)` seçildi |
| 2NF          | Mürəkkəb açardan qismən asılılıqlar          | Tələbə məlumatı `students`, kurs məlumatı `courses` cədvəlinə ayrıldı                             |
| 3NF          | Tranzitiv asılılıq `DeptName → DeptBuilding` | Fakültələr `departments`, müəllimlər `instructors` cədvəlinə ayrıldı                              |

## Nümunə məlumatlar

| Cədvəl           | Sətir sayı |
| ---------------- | ---------- |
| `departments`    | 5          |
| `instructors`    | 8          |
| `students`       | 17         |
| `student_phones` | 20         |
| `courses`        | 11         |
| `enrollments`    | 45         |

Qeydiyyatlar iki semestri əhatə edir: Payız 2026 və Yaz 2026. Məlumatlar sorğuların bütün hallarını əhatə edəcək şəkildə seçilib:

- `AUT402` kursunu heç bir tələbə götürməyib
- `U2617` tələbəsi heç bir kursa yazılmayıb
- `U2601` və `U2602` tələbələri Payız 2026-da 4 kurs götürüb
- bəzi qeydiyyatlarda qiymət hələ yoxdur (`NULL`)

## Sorğular

Hər sorğunun üstündə sualı şərh kimi yazılıb.

| Sorğu | Təsvir                                              | İstifadə olunan konstruksiya |
| ----- | --------------------------------------------------- | ---------------------------- |
| Q1    | Tələbələrin ada görə sıralanması (A → Z)            | `ORDER BY`                   |
| Q2    | Krediti 4 və daha çox olan kurslar                  | `WHERE`                      |
| Q3    | Adı verilmiş hərflə başlayan tələbələr              | `LIKE`                       |
| Q4    | Qeydiyyatlar: tələbə, kurs, semestr, qiymət         | `JOIN`                       |
| Q5    | Kurslar müəllim və fakültə adı ilə                  | çoxlu `JOIN`                 |
| Q6    | Hər kursdakı tələbə sayı (0 tələbəli kurslar daxil) | `LEFT JOIN`, `GROUP BY`      |
| Q7    | Ən azı 3 tələbəsi olan kursların orta qiyməti       | `GROUP BY`, `HAVING`         |
| Q8    | Payız 2026-da 3-dən çox kurs götürən tələbələr      | `GROUP BY`, `HAVING`         |
| Q9    | Orta qiyməti ümumi ortadan yüksək olan tələbələr    | alt sorğu                    |
| Q10   | Hər tələbənin Payız 2026 üzrə ümumi krediti         | `SUM`, `ORDER BY`            |
| Q11   | Bir qeydiyyatın qiymətinin düzəldilməsi             | `UPDATE`                     |
| Q12   | Bir qeydiyyatın silinməsi                           | `DELETE`                     |
