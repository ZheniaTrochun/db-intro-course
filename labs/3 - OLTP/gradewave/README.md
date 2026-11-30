# Лабораторна робота №3: маніпулювання даними SQL (OLTP)

Gradewave: електронний журнал навчальних груп.

Запити виконано в PostgreSQL 18.7 на окремій базі зі схемою й вигаданими даними лабораторної №2. Перед змінами перевірив кількість рядків у кожній таблиці.

| `groups` | `students` | `teachers` | `courses` | `course_offerings` | `enrollments` | `assessments` | `grades` |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 3 | 4 | 3 | 3 | 4 | 5 | 5 | 5 |

## Перелік проведень студента (`SELECT`)

Перевірив, на які дисципліни зараховано студента з ID `2` у першому семестрі 2026/27. Очікував одне проведення, з дисципліни «Бази даних». `SELECT` повернув:

| ID проведення | Рік | Семестр | ID дисципліни | Дисципліна |
| ---: | ---: | ---: | ---: | --- |
| 1 | 2026 | 1 | 1 | Бази даних |

## Створення чернетки (`INSERT`)

Перевірив, що проведення `1` належить викладачеві `1`: запит повернув `true`. Додав «Пробну роботу» з максимумом `20.00` і очікував отримати один рядок у стані `draft`. PostgreSQL повернув `INSERT 0 1`, а перевірочний `SELECT` після `COMMIT` показав:

| ID роботи | ID проведення | Назва | Максимум | Стан |
| ---: | ---: | --- | ---: | --- |
| 6 | 1 | Пробна робота | 20.00 | `draft` |

Щоб перевірити відкат, у новій транзакції додав ще одну чернетку. `INSERT` повернув ID `7` і стан `draft`. Очікував, що після `ROLLBACK` цей запис зникне: пошук за ID `7` повернув 0 рядків.

## Виправлення бала (`UPDATE`)

За роботу `Р1` у зарахуванні `1` стояло `18.00` бала, версія `1`. Перед оновленням заблокував рядок роботи викладача `1` і отримав стан `open`. Зарахування належало до того самого проведення, а перевірка максимуму повернула `true`.

Очікував записати `19.50` і підняти версію до `2`. PostgreSQL повернув `UPDATE 1`, новий бал, версію й час оновлення. Після `COMMIT` окремий `SELECT` підтвердив бал і версію.

Далі спробував записати `17.00` зі старою версією `1`. Робота лишалася відкритою, а бал був допустимий. Як і очікував, PostgreSQL повернув `UPDATE 0`. Запит `EXISTS` підтвердив, що оцінка є, тож причина відмови — застаріла версія. Після `ROLLBACK` значення не змінилися:

| Перевірка | Бал | Версія |
| --- | ---: | ---: |
| Перед оновленням | 18.00 | 1 |
| Після `COMMIT` | 19.50 | 2 |
| Після відкату спроби зі старою версією | 19.50 | 2 |

## Видалення чернетки (`DELETE`)

Заблокував роботу з ID `6` і перевірив, що вона належить викладачеві `1` та має стан `draft`. Очікував видалити один рядок. PostgreSQL повернув `DELETE 1`, а після `COMMIT` пошук за ID `6` повернув 0 рядків.

## Додаток: SQL

Запити з [`transactions.sql`](transactions.sql) у порядку виконання.

```sql
SELECT count(*) FROM groups;
SELECT count(*) FROM students;
SELECT count(*) FROM teachers;
SELECT count(*) FROM courses;
SELECT count(*) FROM course_offerings;
SELECT count(*) FROM enrollments;
SELECT count(*) FROM assessments;
SELECT count(*) FROM grades;

SELECT o.id, o.academic_year, o.term, c.id AS course_id, c.title AS course_title
FROM enrollments AS e
JOIN course_offerings AS o ON o.id = e.offering_id
JOIN courses AS c ON c.id = o.course_id
WHERE e.student_id = 2 AND o.academic_year = 2026 AND o.term = 1
ORDER BY c.title, o.id
LIMIT 20 OFFSET 0;

BEGIN;

SELECT EXISTS (
    SELECT 1 FROM course_offerings WHERE id = 1 AND teacher_id = 1
);

INSERT INTO assessments (offering_id, title, max_score)
VALUES (1, 'Пробна робота', 20.00)
RETURNING id, offering_id, title, max_score::text AS max_score, status;

COMMIT;

SELECT id, offering_id, title, max_score, status
FROM assessments
WHERE id = 6;

BEGIN;

SELECT EXISTS (
    SELECT 1 FROM course_offerings WHERE id = 1 AND teacher_id = 1
);

INSERT INTO assessments (offering_id, title, max_score)
VALUES (1, 'Чернетка для відкату', 10.00)
RETURNING id, offering_id, title, max_score::text AS max_score, status;

ROLLBACK;

SELECT id, title
FROM assessments
WHERE id = 7;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 1 AND o.teacher_id = 1
FOR UPDATE OF a;

SELECT (19.50 <= a.max_score)::boolean AS within_maximum
FROM assessments AS a
JOIN enrollments AS e ON e.offering_id = a.offering_id
WHERE a.id = 1 AND e.id = 1;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1;

UPDATE grades
SET points = 19.50,
    version = version + 1,
    updated_at = clock_timestamp()
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1
RETURNING assessment_id, enrollment_id, points::text AS points, version, updated_at;

COMMIT;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 1 AND o.teacher_id = 1
FOR UPDATE OF a;

SELECT (17.00 <= a.max_score)::boolean AS within_maximum
FROM assessments AS a
JOIN enrollments AS e ON e.offering_id = a.offering_id
WHERE a.id = 1 AND e.id = 1;

UPDATE grades
SET points = 17.00,
    version = version + 1,
    updated_at = clock_timestamp()
WHERE assessment_id = 1 AND enrollment_id = 1 AND version = 1
RETURNING assessment_id, enrollment_id, points::text AS points, version, updated_at;

SELECT EXISTS (
    SELECT 1 FROM grades WHERE assessment_id = 1 AND enrollment_id = 1
);

ROLLBACK;

SELECT points, version
FROM grades
WHERE assessment_id = 1 AND enrollment_id = 1;

BEGIN;

SELECT a.status
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE a.id = 6 AND o.teacher_id = 1
FOR UPDATE OF a;

DELETE FROM assessments WHERE id = 6;

COMMIT;

SELECT id, title
FROM assessments
WHERE id = 6;
```
