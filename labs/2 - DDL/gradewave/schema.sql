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
