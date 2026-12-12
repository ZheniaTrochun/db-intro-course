# Лабораторна робота №4: аналітичні запити SQL (OLAP)

Gradewave: електронний журнал навчальних груп.

Запустив запити в PostgreSQL 18.7 на окремій базі з даними лабораторної №2. У `course_offerings` для кожного проведення записані дисципліна, група й викладач. Зарахування студентів зберігаються в `enrollments`, роботи за кожним проведенням у `assessments`.

Оцінку в `grades` шукаю за парою `(enrollment_id, assessment_id)`. Якщо такого рядка немає, роботу ще не оцінили. Бал `0.00` теж рахується як оцінка.

## Агрегації

### Загальна статистика

За допомогою `COUNT`, `SUM`, `AVG`, `MIN` і `MAX` порахував кількість оцінок, суму, середнє та крайні значення в балах. Щоб порівняти роботи з різними максимумами, далі використовую відсотки.

| Оцінок | Сума | Середній бал | Мінімум | Максимум |
| ---: | ---: | ---: | ---: | ---: |
| 5 | 58.00 | 11.60 | 0.00 | 24.00 |

### A1. Середній результат за проведенням

Спочатку перевів кожну оцінку у відсотки від максимуму за роботу. За допомогою `GROUP BY` порахував середнє для кожного проведення й округлив його до двох знаків. Через `HAVING` залишив проведення, де є хоча б одна оцінка. За перший семестр 2026/27 отримав два рядки:

| ID проведення | Дисципліна | Група | Оцінок | Середній результат |
| ---: | --- | --- | ---: | ---: |
| 1 | Бази даних | ГРУПА-1 | 3 | 73.33% |
| 2 | Комп’ютерні мережі | ГРУПА-2 | 1 | 60.00% |

З `HAVING count(*) >= 2` лишилося тільки проведення `1`. За другий семестр запит повернув проведення `4` з однією оцінкою й середнім `0.00%`.

### A2. Частка оцінок від 60%

Для кожної групи порахував через `COUNT(*) FILTER`, скільки оцінок досягли порога. Умова `100 * points >= 60 * max_score` зараховує і рівно 60%. Округлив лише готову частку.

| ID групи | Група | Оцінок | Від 60% | Частка |
| ---: | --- | ---: | ---: | ---: |
| 1 | ГРУПА-1 | 3 | 2 | 66.67% |
| 2 | ГРУПА-2 | 1 | 1 | 100.00% |

### A3. Розподіл оцінок

Розподілив оцінки за трьома діапазонами через `CASE`. Почав з повного списку діапазонів і приєднав до нього підраховані кількості через `LEFT JOIN`. Якщо в діапазоні немає оцінок, у результаті стоїть нуль.

| Діапазон, % | Оцінок |
| --- | ---: |
| `[0; 60)` | 1 |
| `[60; 90)` | 2 |
| `[90; 100]` | 1 |

За другий семестр кількості становили `1`, `0` і `0`: нульовий бал потрапив до першого діапазону.

### A4. Відкриті роботи без оцінки

Для кожного зарахування взяв відкриті роботи з того самого проведення. Через `LEFT JOIN` перевірив, чи є оцінка для кожної пари «зарахування і робота». Для кожного студента в межах проведення порахував роботи, за які оцінки ще немає.

| ID студента | Студент | ID проведення | Дисципліна | Група | Без оцінки |
| ---: | --- | ---: | --- | --- | ---: |
| 2 | Студент Тестовий 2 | 1 | Бази даних | ГРУПА-1 | 1 |

За другий семестр запит повернув 0 рядків: `Р4` є чернеткою, а за `Р5` виставлено 0 балів.

## З’єднання таблиць

### `INNER JOIN`: виставлені оцінки

Почав із таблиці оцінок, тому у вибірці за 2026/27 є тільки виставлені бали. З інших таблиць узяв ПІБ студента та назви дисципліни й роботи.

| Студент | Дисципліна | Робота | Бал |
| --- | --- | --- | ---: |
| Студент Тестовий 1 | Бази даних | Р1 | 18.00 |
| Студент Тестовий 2 | Бази даних | Р1 | 10.00 |
| Студент Тестовий 1 | Бази даних | Р2 | 24.00 |
| Студент Тестовий 3 | Комп’ютерні мережі | Р3 | 6.00 |
| Студент Тестовий 1 | Бази даних | Р5 | 0.00 |

### `LEFT JOIN`: роботи студента

Вибрав усі відкриті роботи студента `2` за перший семестр. За `Р2` оцінки ще немає, тому в рядку цієї роботи замість бала стоїть `NULL`.

| Дисципліна | Робота | Максимум | Бал |
| --- | --- | ---: | ---: |
| Бази даних | Р1 | 20.00 | 10.00 |
| Бази даних | Р2 | 30.00 | `NULL` |

### `FULL OUTER JOIN`: зарахування за два семестри

Порахував зарахування в кожній групі окремо за семестрами, а потім з’єднав ці підсумки. `ГРУПА-2` є тільки в першому семестрі, `ГРУПА-3` тільки в другому. Обидві групи залишилися в результаті.

| Група | Перший семестр | Другий семестр |
| --- | ---: | ---: |
| ГРУПА-1 | 2 | 1 |
| ГРУПА-2 | 1 | 0 |
| ГРУПА-3 | 0 | 1 |

## Підзапити

### `EXISTS`: хоча б одна оцінка нижче 60%

Перевірив оцінки за перший семестр. У вибірку потрапив один студент з ID `2` (Студент Тестовий 2): за `Р1` він отримав `10.00` із `20.00`.

### `NOT EXISTS`: роботи без жодної оцінки

За весь 2026/27 навчальний рік запит не повернув жодного рядка. За кожну відкриту роботу виставили хоча б одну оцінку. Зокрема, за `Р2` один студент уже має бал, тож ця робота до вибірки не потрапила.

### Скалярний підзапит: оцінки вище середнього за роботу

Порівняв кожну оцінку із середнім балом за ту саму роботу. Максимум за одну роботу для всіх однаковий, тому для порівняння достатньо балів. За перший семестр вище середнього була лише одна оцінка: `18.00` за `Р1`, де середнє становить `14.00`.

| Студент | Робота | Бал | Максимум | Результат |
| --- | --- | ---: | ---: | ---: |
| Студент Тестовий 1 | Р1 | 18.00 | 20.00 | 90.00% |

## Додаток: SQL

Запити з [`reports.sql`](reports.sql) у порядку виконання.

```sql
SELECT count(*) AS grade_count,
       sum(points) AS total_points,
       round(avg(points), 2) AS average_points,
       min(points) AS min_points,
       max(points) AS max_points
FROM grades;

SELECT o.id AS offering_id, c.title AS course_title, gr.code AS group_code,
       count(*) AS grade_count,
       round(avg(100.0 * g.points / a.max_score), 2) AS average_percent
FROM course_offerings AS o
JOIN courses AS c ON c.id = o.course_id
JOIN groups AS gr ON gr.id = o.group_id
JOIN assessments AS a ON a.offering_id = o.id
JOIN grades AS g ON g.assessment_id = a.id
JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
WHERE o.academic_year = 2026 AND o.term = 1
GROUP BY o.id, c.title, gr.code
HAVING count(*) >= 1
ORDER BY gr.code, c.title, o.id;

WITH counts AS (
    SELECT gr.id AS group_id, gr.code AS group_code, count(*) AS grade_count,
           count(*) FILTER (WHERE 100 * g.points >= 60 * a.max_score) AS passing_count
    FROM course_offerings AS o
    JOIN groups AS gr ON gr.id = o.group_id
    JOIN assessments AS a ON a.offering_id = o.id
    JOIN grades AS g ON g.assessment_id = a.id
    JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY gr.id, gr.code
)
SELECT group_id, group_code, grade_count, passing_count,
       round(100.0 * passing_count / grade_count, 2) AS passing_percent
FROM counts
ORDER BY group_code, group_id;

WITH ranges AS (
    SELECT 1 AS bucket, '[0; 60)'::text AS label
    UNION ALL SELECT 2, '[60; 90)'
    UNION ALL SELECT 3, '[90; 100]'
), counts AS (
    SELECT CASE WHEN 100 * g.points < 60 * a.max_score THEN 1
                WHEN 100 * g.points < 90 * a.max_score THEN 2
                ELSE 3 END AS bucket,
           count(*) AS grade_count
    FROM course_offerings AS o
    JOIN assessments AS a ON a.offering_id = o.id
    JOIN grades AS g ON g.assessment_id = a.id
    JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY 1
)
SELECT ranges.label AS range, coalesce(counts.grade_count, 0) AS grade_count
FROM ranges
LEFT JOIN counts USING (bucket)
ORDER BY ranges.bucket;

SELECT s.id AS student_id, s.full_name, o.id AS offering_id, c.title AS course_title,
       gr.code AS group_code, count(*) AS missing_count
FROM course_offerings AS o
JOIN courses AS c ON c.id = o.course_id
JOIN groups AS gr ON gr.id = o.group_id
JOIN enrollments AS e ON e.offering_id = o.id
JOIN students AS s ON s.id = e.student_id
JOIN assessments AS a ON a.offering_id = o.id AND a.status = 'open'
LEFT JOIN grades AS g ON g.assessment_id = a.id AND g.enrollment_id = e.id
WHERE o.academic_year = 2026 AND o.term = 1 AND g.enrollment_id IS NULL
GROUP BY s.id, o.id, c.title, gr.code
ORDER BY gr.code, c.title, s.full_name, o.id, s.id;

SELECT s.full_name, c.title AS course_title, a.title AS assessment_title, g.points
FROM grades AS g
INNER JOIN assessments AS a ON a.id = g.assessment_id
INNER JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = a.offering_id
INNER JOIN students AS s ON s.id = e.student_id
INNER JOIN course_offerings AS o ON o.id = a.offering_id
INNER JOIN courses AS c ON c.id = o.course_id
WHERE o.academic_year = 2026
ORDER BY o.term, o.id, a.id, e.id;

SELECT c.title AS course_title, a.title AS assessment_title, a.max_score, g.points
FROM enrollments AS e
JOIN course_offerings AS o ON o.id = e.offering_id
JOIN courses AS c ON c.id = o.course_id
JOIN assessments AS a ON a.offering_id = o.id AND a.status = 'open'
LEFT JOIN grades AS g ON g.assessment_id = a.id AND g.enrollment_id = e.id
WHERE e.student_id = 2 AND o.academic_year = 2026 AND o.term = 1
ORDER BY c.title, a.title, a.id;

WITH first_term AS (
    SELECT o.group_id, count(*) AS enrollment_count
    FROM course_offerings AS o
    JOIN enrollments AS e ON e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 1
    GROUP BY o.group_id
), second_term AS (
    SELECT o.group_id, count(*) AS enrollment_count
    FROM course_offerings AS o
    JOIN enrollments AS e ON e.offering_id = o.id
    WHERE o.academic_year = 2026 AND o.term = 2
    GROUP BY o.group_id
)
SELECT gr.code AS group_code, coalesce(f.enrollment_count, 0) AS first_term,
       coalesce(s.enrollment_count, 0) AS second_term
FROM first_term AS f
FULL OUTER JOIN second_term AS s USING (group_id)
JOIN groups AS gr ON gr.id = coalesce(f.group_id, s.group_id)
ORDER BY gr.code;

SELECT s.id, s.full_name
FROM students AS s
WHERE EXISTS (
    SELECT 1
    FROM enrollments AS e
    JOIN course_offerings AS o ON o.id = e.offering_id
    JOIN grades AS g ON g.enrollment_id = e.id
    JOIN assessments AS a ON a.id = g.assessment_id AND a.offering_id = o.id
    WHERE e.student_id = s.id AND o.academic_year = 2026 AND o.term = 1
      AND 100 * g.points < 60 * a.max_score
)
ORDER BY s.id;

SELECT a.id, a.title, o.term
FROM assessments AS a
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE o.academic_year = 2026 AND a.status = 'open'
  AND NOT EXISTS (
    SELECT 1
    FROM grades AS g
    JOIN enrollments AS e ON e.id = g.enrollment_id
    WHERE g.assessment_id = a.id AND e.offering_id = a.offering_id
)
ORDER BY o.term, a.id;

SELECT s.full_name, a.title AS assessment_title, g.points, a.max_score,
       round(100.0 * g.points / a.max_score, 2) AS grade_percent
FROM grades AS g
JOIN assessments AS a ON a.id = g.assessment_id
JOIN enrollments AS e ON e.id = g.enrollment_id AND e.offering_id = a.offering_id
JOIN students AS s ON s.id = e.student_id
JOIN course_offerings AS o ON o.id = a.offering_id
WHERE o.academic_year = 2026 AND o.term = 1
  AND g.points > (
    SELECT avg(other.points)
    FROM grades AS other
    JOIN enrollments AS other_enrollment ON other_enrollment.id = other.enrollment_id
    WHERE other.assessment_id = a.id AND other_enrollment.offering_id = a.offering_id
)
ORDER BY a.id, s.id;
```
