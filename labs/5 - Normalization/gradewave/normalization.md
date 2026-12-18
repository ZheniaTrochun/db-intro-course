# Лабораторна робота №5: нормалізація бази даних

Gradewave: електронний журнал навчальних груп.

У схемі лабораторної №2 таблиця `grades` зберігала ПІБ студента в `student_name` і назву роботи в `assessment_title`. У двох оцінках для зарахування `1`, наприклад, записано той самий ПІБ: «Студент Тестовий 1».

Якщо виправити ПІБ у `students` або назву роботи в `assessments`, у вже виставлених оцінках залишиться старий текст. Коли додаєш оцінку, обидва значення треба вписати ще раз. Якщо ж видалити останню оцінку за роботу, назва не загубиться: вона є в `assessments`.

## Ключі та функціональні залежності

Якщо праворуч від стрілки кілька полів, кожне з них окремо залежить від лівої частини. Для альтернативного ключа записав лише залежність до `id`: решту полів він визначає через `id`.

| Таблиця | Кандидатні ключі (PK перший) | Мінімальний набір залежностей | Початкова форма |
| --- | --- | --- | --- |
| `groups` | `id`, `code` | `id -> code`; `code -> id` | 3НФ |
| `students` | `id`, `student_number` | `id -> group_id, student_number, full_name`; `student_number -> id` | 3НФ |
| `teachers` | `id`, `email` | `id -> full_name, email`; `email -> id` | 3НФ |
| `courses` | `id`, `code` | `id -> code, title`; `code -> id` | 3НФ |
| `course_offerings` | `id`, `(course_id, group_id, academic_year, term)` | `id -> course_id, group_id, teacher_id, academic_year, term`; `(course_id, group_id, academic_year, term) -> id` | 3НФ |
| `enrollments` | `id`, `(offering_id, student_id)` | `id -> offering_id, student_id, enrolled_at`; `(offering_id, student_id) -> id` | 3НФ |
| `assessments` | `id`, `(offering_id, title)` | `id -> offering_id, title, max_score, status`; `(offering_id, title) -> id` | 3НФ |
| `grades` | `(enrollment_id, assessment_id)` | `(enrollment_id, assessment_id) -> points, feedback, updated_at, version`; `enrollment_id -> student_name`; `assessment_id -> assessment_title` | 1НФ |

Дві останні залежності в `grades` описують, звідки взялися копії. Початкова схема дозволяла записати в ці поля текст, який не збігався з оригіналом, тому перед видаленням я звірив обидві копії.

## Перехід до 3НФ

### 1НФ: початковий вигляд

У кожному полі `grades` одне значення. Первинний ключ складений із двох зовнішніх ключів: `enrollment_id` посилається на `enrollments.id`, а `assessment_id` на `assessments.id`.

| Етап | PK | Неключові поля `grades` |
| --- | --- | --- |
| Початкова 1НФ | `(enrollment_id, assessment_id)` | `points`, `feedback`, `updated_at`, `version`, `student_name`, `assessment_title` |
| Після переходу до 2НФ і перевірки 3НФ | `(enrollment_id, assessment_id)` | `points`, `feedback`, `updated_at`, `version` |

### 2НФ: прибираю залежності від частини ключа

Назву роботи можна знайти за `assessment_id`. Щоб знайти ПІБ, беру `enrollment_id`, за ним знаходжу `enrollments.student_id` і читаю `students.full_name`. Обидва скопійовані стовпці видалив із `grades`. Таблиці, з яких беруться ці дані, лишилися без змін:

| Таблиця | Поля та ключі |
| --- | --- |
| `students` | `id` (PK), `group_id` (FK), `student_number` (UNIQUE), `full_name` |
| `enrollments` | `id` (PK), `offering_id` (FK), `student_id` (FK), `enrolled_at`; `UNIQUE (offering_id, student_id)` |
| `assessments` | `id` (PK), `offering_id` (FK), `title`, `max_score`, `status`; `UNIQUE (offering_id, title)` |

ПІБ і назву більше не треба вписувати разом з оцінкою. Журнал читає їх через `JOIN`, тому після виправлення ПІБ чи назви одразу показує актуальний текст.

### 3НФ: перевіряю решту залежностей

Після видалення копій `points`, `feedback`, `updated_at` і `version` залежать від повної пари `(enrollment_id, assessment_id)`. Одне неключове поле не визначає інше, тож `grades` уже в 3НФ. Інші сім таблиць не змінював: у їхніх залежностях ліва частина завжди є кандидатним ключем.

## Оновлена ER-діаграма

```mermaid
erDiagram
    direction LR

    groups ||..o{ students : group_id
    groups ||..o{ course_offerings : group_id
    teachers ||..o{ course_offerings : teacher_id
    courses ||..o{ course_offerings : course_id
    students ||..o{ enrollments : student_id
    course_offerings ||..o{ enrollments : offering_id
    course_offerings ||..o{ assessments : offering_id
    enrollments ||--o{ grades : enrollment_id
    assessments ||--o{ grades : assessment_id

    groups {
        bigint id PK
        text code UK
    }

    students {
        bigint id PK
        bigint group_id FK
        text student_number UK
        text full_name
    }

    teachers {
        bigint id PK
        text full_name
        text email UK
    }

    courses {
        bigint id PK
        text code UK
        text title
    }

    course_offerings {
        bigint id PK
        bigint course_id FK
        bigint group_id FK
        bigint teacher_id FK
        smallint academic_year
        smallint term
    }

    enrollments {
        bigint id PK
        bigint offering_id FK
        bigint student_id FK
        timestamptz enrolled_at
    }

    assessments {
        bigint id PK
        bigint offering_id FK
        text title
        numeric max_score "numeric(6,2)"
        text status
    }

    grades {
        bigint enrollment_id PK, FK
        bigint assessment_id PK, FK
        numeric points "numeric(6,2)"
        text feedback "NULL допустимий"
        timestamptz updated_at
        integer version
    }
```

Обидві позначки `PK` у `grades` утворюють один ключ `(enrollment_id, assessment_id)`. Складені `UNIQUE` для `course_offerings`, `enrollments` та `assessments` наведені в таблиці залежностей.

[Експорт цієї діаграми у SVG](er-diagram.svg).

Повний DDL з типами, зовнішніми ключами й обмеженнями є у [`schema.sql`](schema.sql). У схемі залишив `assessments.max_score` для максимального бала й `grades.feedback` для коментаря.

## Перевірка в PostgreSQL

Запустив [`normalize.sql`](normalize.sql) у PostgreSQL 18.7 на копії бази лабораторної №2. Скрипт заблокував запис на час звірки. На початкових даних PostgreSQL повідомив:

```text
NOTICE: Copied grade attributes: 0 mismatches
```

Окремо перевірив неправильний ПІБ і неправильну назву роботи. Обидві спроби дали однакову помилку, а після відкату в таблиці залишилися обидва стовпці:

```text
ERROR: Copied grade attributes differ in 1 row(s)
```

На копії без розбіжностей після нормалізації залишилися всі 32 рядки. Бали, час оновлення та версії збіглися з початковими. Запит `count(*)` і `count(feedback)` повернув:

| `grade_count` | `feedback_count` |
| ---: | ---: |
| 5 | 3 |

ПІБ і назви робіт для журналу дістав запитом із додатка:

| Зарахування | Робота (ID) | Студент | Робота | Бал |
| ---: | ---: | --- | --- | ---: |
| 1 | 1 | Студент Тестовий 1 | Р1 | 18.00 |
| 1 | 2 | Студент Тестовий 1 | Р2 | 24.00 |
| 2 | 1 | Студент Тестовий 2 | Р1 | 10.00 |
| 3 | 3 | Студент Тестовий 3 | Р3 | 6.00 |
| 5 | 5 | Студент Тестовий 1 | Р5 | 0.00 |

Ще раз створив схему на порожній базі з `schema.sql`. Порівняв її зі схемою після `ALTER TABLE`: збіглися стовпці та їхні типи, значення за замовчуванням, ключі, обмеження й індекси. Результати всіх 11 запитів лабораторної №4 після нормалізації не змінилися.

## Додаток: SQL

### Зміна наявної схеми

```sql
BEGIN;

LOCK TABLE assessments, enrollments, students IN SHARE MODE;
LOCK TABLE grades IN ACCESS EXCLUSIVE MODE;

DO $$
DECLARE
    mismatches bigint;
BEGIN
    SELECT count(*) INTO mismatches
    FROM grades AS g
    JOIN enrollments AS e ON e.id = g.enrollment_id
    JOIN students AS s ON s.id = e.student_id
    JOIN assessments AS a ON a.id = g.assessment_id
    WHERE g.student_name IS DISTINCT FROM s.full_name
       OR g.assessment_title IS DISTINCT FROM a.title;

    IF mismatches > 0 THEN
        RAISE EXCEPTION 'Copied grade attributes differ in % row(s)', mismatches;
    END IF;

    RAISE NOTICE 'Copied grade attributes: % mismatches', mismatches;
END;
$$;

ALTER TABLE grades
    DROP COLUMN student_name,
    DROP COLUMN assessment_title;

COMMIT;
```

### Перевірка збережених оцінок

```sql
SELECT count(*) AS grade_count, count(feedback) AS feedback_count
FROM grades;

SELECT g.enrollment_id, g.assessment_id, s.full_name, a.title, g.points
FROM grades AS g
JOIN enrollments AS e ON e.id = g.enrollment_id
JOIN students AS s ON s.id = e.student_id
JOIN assessments AS a ON a.id = g.assessment_id
ORDER BY g.enrollment_id, g.assessment_id;
```
