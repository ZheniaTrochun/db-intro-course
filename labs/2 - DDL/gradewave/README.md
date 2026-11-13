# Лабораторна робота №2: від ER-моделі до схеми PostgreSQL

Gradewave: електронний журнал навчальних груп.

## ER-діаграма

За цією діаграмою створено схему в PostgreSQL. Підписи на лініях відповідають назвам стовпців із зовнішніми ключами.

```mermaid
erDiagram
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
        text student_name
        text assessment_title
    }
```

Позначення: `PK` (первинний ключ), `FK` (зовнішній ключ), `UK` (унікальне значення в окремому стовпці). У `grades` дві позначки `PK` належать одному складеному ключу `(enrollment_id, assessment_id)`.

## Перетворення ER-моделі на схему PostgreSQL

У [`schema.sql`](schema.sql) кожній сутності відповідає окрема команда `CREATE TABLE`.

Кожен студент належить до однієї групи: `students.group_id` посилається на `groups.id`. У групі може бути кілька студентів або ще жодного.

Зв’язки M:N мають свої таблиці. `enrollments` поєднує студента й проведення через два зовнішні ключі, а `UNIQUE (offering_id, student_id)` не дозволяє зарахувати студента двічі. У `grades` зберігається бал за роботу. Ключ `(enrollment_id, assessment_id)` дозволяє записати лише одну оцінку для цієї пари.

| Таблиця | Призначення і стовпці | Ключі й обмеження |
| --- | --- | --- |
| `groups` | Навчальні групи: `id bigint`, `code text`. | PK `id`; `UNIQUE (code)`. |
| `students` | Студенти: `id bigint`, `group_id bigint`, `student_number text`, `full_name text`. | PK `id`; FK `group_id` посилається на `groups.id`; `UNIQUE (student_number)`. |
| `teachers` | Викладачі: `id bigint`, `full_name text`, `email text`. | PK `id`; `UNIQUE (email)`. |
| `courses` | Дисципліни: `id bigint`, `code text`, `title text`. | PK `id`; `UNIQUE (code)`. |
| `course_offerings` | Проведення дисципліни: `id bigint`, `course_id bigint`, `group_id bigint`, `teacher_id bigint`, `academic_year smallint`, `term smallint`. | PK `id`; FK на `courses.id`, `groups.id`, `teachers.id`; `UNIQUE (course_id, group_id, academic_year, term)`. Рік від 2000 до 9998. Семестр: 1 або 2. |
| `enrollments` | Зарахування: `id bigint`, `offering_id bigint`, `student_id bigint`, `enrolled_at timestamptz`. | PK `id`; FK на `course_offerings.id` і `students.id`; `UNIQUE (offering_id, student_id)`. Типовий час зарахування: `CURRENT_TIMESTAMP`. |
| `assessments` | Оцінювані роботи: `id bigint`, `offering_id bigint`, `title text`, `max_score numeric(6,2)`, `status text`. | PK `id`; FK на `course_offerings.id`; `UNIQUE (offering_id, title)`. Максимальний бал від `0.01` до `9999.99`. Допустимі стани: `draft` (за замовчуванням) та `open`. |
| `grades` | Оцінки: `enrollment_id bigint`, `assessment_id bigint`, `points numeric(6,2)`, `feedback text`, `updated_at timestamptz`, `version integer`, `student_name text`, `assessment_title text`. | PK `(enrollment_id, assessment_id)`; FK на `enrollments.id` і `assessments.id`. Бал від `0` до `9999.99`, версія додатна й починається з `1`. Типове значення часу оновлення: `CURRENT_TIMESTAMP`. |

PostgreSQL сам генерує одиночні `id` через `GENERATED ALWAYS AS IDENTITY`. Усі стовпці мають `NOT NULL`, крім `grades.feedback`. Обмеження `ON DELETE RESTRICT ON UPDATE RESTRICT` захищає батьківський запис: поки на нього є посилання, його не можна видалити чи змінити його ключ. Для кодів і номерів потрібен верхній регістр, для пошти потрібен нижній. Обов’язкові текстові поля не можуть бути порожніми або мати пробіли на початку чи в кінці.

У `grades.student_name` і `grades.assessment_title` збережено копії ПІБ студента й назви роботи. Ці поля знадобляться для нормалізації в лабораторній №5. У лабораторній №3 транзакції перевірятимуть, чи студент належить до потрібної групи, чи робота відкрита, чи робота й зарахування належать до одного проведення та чи бал не перевищує максимум за роботу.

Додаткові індекси підтримують пошук проведень викладача за періодом (`course_offerings_teacher_period_idx`), зарахувань студента (`enrollments_student_offering_idx`) та оцінок за роботою (`grades_assessment_enrollment_idx`).

## Створення таблиць і вставлення даних

Командами `CREATE TABLE` зі [`schema.sql`](schema.sql) створено вісім таблиць, починаючи з тих, на які посилаються зовнішні ключі. Наприклад, `groups` створено до `students` і `course_offerings`. Після таблиць `CREATE INDEX` створив три додаткові індекси.

Команди `INSERT INTO` зі [`seed.sql`](seed.sql) додали 32 рядки вигаданих даних. Першою заповнено таблицю `groups`: PostgreSQL повернув `INSERT 0 3`. Повний SQL наведено в [додатку](#додаток-sql).

## Перевірка заповнення

Кількість рядків перевірено окремим запитом для кожної таблиці:

```sql
SELECT count(*) FROM groups;
SELECT count(*) FROM students;
SELECT count(*) FROM teachers;
SELECT count(*) FROM courses;
SELECT count(*) FROM course_offerings;
SELECT count(*) FROM enrollments;
SELECT count(*) FROM assessments;
SELECT count(*) FROM grades;
```

Після запуску обох скриптів на чистій базі PostgreSQL 18.7 отримано такі результати:

| Таблиця | Рядків |
| --- | ---: |
| `groups` | 3 |
| `students` | 4 |
| `teachers` | 3 |
| `courses` | 3 |
| `course_offerings` | 4 |
| `enrollments` | 5 |
| `assessments` | 5 |
| `grades` | 5 |

Збережені бали з `grades`:

```sql
SELECT enrollment_id, assessment_id, points
FROM grades
ORDER BY enrollment_id, assessment_id;
```

| `enrollment_id` | `assessment_id` | `points` |
| ---: | ---: | ---: |
| 1 | 1 | 18.00 |
| 1 | 2 | 24.00 |
| 2 | 1 | 10.00 |
| 3 | 3 | 6.00 |
| 5 | 5 | 0.00 |

Пара `(5, 5)` має оцінку 0 балів. Пари `(2, 2)` у таблиці немає, бо оцінку ще не виставлено.

PostgreSQL відхилив три пробні зміни: повторний код групи (`23505`, `UNIQUE`), посилання на неіснуючу групу (`23503`, FK) і від’ємний бал (`23514`, `CHECK`).

## Додаток: SQL

### Створення таблиць та індексів

```sql
BEGIN;

CREATE TABLE groups (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL UNIQUE CHECK (code <> '' AND code = upper(btrim(code)))
);

CREATE TABLE students (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    group_id bigint NOT NULL REFERENCES groups ON DELETE RESTRICT ON UPDATE RESTRICT,
    student_number text NOT NULL UNIQUE CHECK (
        student_number <> '' AND student_number = upper(btrim(student_number))
    ),
    full_name text NOT NULL CHECK (full_name <> '' AND full_name = btrim(full_name))
);

CREATE TABLE teachers (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL CHECK (full_name <> '' AND full_name = btrim(full_name)),
    email text NOT NULL UNIQUE CHECK (email <> '' AND email = lower(btrim(email)))
);

CREATE TABLE courses (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code text NOT NULL UNIQUE CHECK (code <> '' AND code = upper(btrim(code))),
    title text NOT NULL CHECK (title <> '' AND title = btrim(title))
);

CREATE TABLE course_offerings (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    course_id bigint NOT NULL REFERENCES courses ON DELETE RESTRICT ON UPDATE RESTRICT,
    group_id bigint NOT NULL REFERENCES groups ON DELETE RESTRICT ON UPDATE RESTRICT,
    teacher_id bigint NOT NULL REFERENCES teachers ON DELETE RESTRICT ON UPDATE RESTRICT,
    academic_year smallint NOT NULL CHECK (academic_year BETWEEN 2000 AND 9998),
    term smallint NOT NULL CHECK (term IN (1, 2)),
    UNIQUE (course_id, group_id, academic_year, term)
);

CREATE TABLE enrollments (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    offering_id bigint NOT NULL REFERENCES course_offerings ON DELETE RESTRICT ON UPDATE RESTRICT,
    student_id bigint NOT NULL REFERENCES students ON DELETE RESTRICT ON UPDATE RESTRICT,
    enrolled_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE (offering_id, student_id)
);

CREATE TABLE assessments (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    offering_id bigint NOT NULL REFERENCES course_offerings ON DELETE RESTRICT ON UPDATE RESTRICT,
    title text NOT NULL CHECK (title <> '' AND title = btrim(title)),
    max_score numeric(6,2) NOT NULL CHECK (max_score > 0 AND max_score <= 9999.99),
    status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'open')),
    UNIQUE (offering_id, title)
);

CREATE TABLE grades (
    enrollment_id bigint NOT NULL REFERENCES enrollments ON DELETE RESTRICT ON UPDATE RESTRICT,
    assessment_id bigint NOT NULL REFERENCES assessments ON DELETE RESTRICT ON UPDATE RESTRICT,
    points numeric(6,2) NOT NULL CHECK (points BETWEEN 0 AND 9999.99),
    feedback text,
    updated_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
    version integer NOT NULL DEFAULT 1 CHECK (version > 0),
    student_name text NOT NULL CHECK (student_name <> '' AND student_name = btrim(student_name)),
    assessment_title text NOT NULL CHECK (
        assessment_title <> '' AND assessment_title = btrim(assessment_title)
    ),
    PRIMARY KEY (enrollment_id, assessment_id)
);

CREATE INDEX course_offerings_teacher_period_idx
    ON course_offerings (teacher_id, academic_year, term, id);

CREATE INDEX enrollments_student_offering_idx
    ON enrollments (student_id, offering_id);

CREATE INDEX grades_assessment_enrollment_idx
    ON grades (assessment_id, enrollment_id);

COMMIT;
```

### Вставлення тестових даних

```sql
BEGIN;

INSERT INTO groups (code) VALUES
    ('ГРУПА-1'),
    ('ГРУПА-2'),
    ('ГРУПА-3');

INSERT INTO students (group_id, student_number, full_name) VALUES
    (1, 'СТУДЕНТ-1', 'Студент Тестовий 1'),
    (1, 'СТУДЕНТ-2', 'Студент Тестовий 2'),
    (2, 'СТУДЕНТ-3', 'Студент Тестовий 3'),
    (3, 'СТУДЕНТ-4', 'Студент Тестовий 4');

INSERT INTO teachers (full_name, email) VALUES
    ('Вчитель Тестовий 1', 'teacher1@example.test'),
    ('Вчитель Тестовий 2', 'teacher2@example.test'),
    ('Вчитель Тестовий 3', 'teacher3@example.test');

INSERT INTO courses (code, title) VALUES
    ('DB', 'Бази даних'),
    ('NET', 'Комп’ютерні мережі'),
    ('MATH', 'Дискретна математика');

INSERT INTO course_offerings (course_id, group_id, teacher_id, academic_year, term) VALUES
    (1, 1, 1, 2026, 1),
    (2, 2, 2, 2026, 1),
    (3, 3, 3, 2026, 2),
    (1, 1, 1, 2026, 2);

INSERT INTO enrollments (offering_id, student_id) VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (3, 4),
    (4, 1);

INSERT INTO assessments (offering_id, title, max_score, status) VALUES
    (1, 'Р1', 20, 'open'),
    (1, 'Р2', 30, 'open'),
    (2, 'Р3', 10, 'open'),
    (3, 'Р4', 15, 'draft'),
    (4, 'Р5', 20, 'open');

INSERT INTO grades (
    enrollment_id,
    assessment_id,
    points,
    feedback,
    student_name,
    assessment_title
) VALUES
    (1, 1, 18, 'Тестовий коментар 1', 'Студент Тестовий 1', 'Р1'),
    (2, 1, 10, 'Тестовий коментар 2', 'Студент Тестовий 2', 'Р1'),
    (1, 2, 24, 'Тестовий коментар 3', 'Студент Тестовий 1', 'Р2'),
    (3, 3, 6, NULL, 'Студент Тестовий 3', 'Р3'),
    (5, 5, 0, NULL, 'Студент Тестовий 1', 'Р5');

COMMIT;
```
