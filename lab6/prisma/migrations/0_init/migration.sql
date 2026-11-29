CREATE TYPE student_status AS ENUM ('enrolled', 'on_leave', 'graduated', 'expelled');
CREATE TYPE user_status AS ENUM ('active', 'blocked');
CREATE TYPE application_status AS ENUM ('submitted', 'accepted', 'rejected');

CREATE TABLE dorms (
    dorm_id SERIAL PRIMARY KEY,
    dorm_number INTEGER NOT NULL UNIQUE CHECK (dorm_number > 0),
    address VARCHAR(150) UNIQUE NOT NULL CHECK (address = trim(address) AND address <> '')
);

CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL
        CHECK (department_name = trim(department_name) AND department_name <> '')
);

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL
        CHECK (first_name = trim(first_name) AND first_name <> ''),
    last_name VARCHAR(50) NOT NULL
        CHECK (last_name = trim(last_name) AND last_name <> ''),
    email VARCHAR(150) UNIQUE NOT NULL
        CHECK (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$'),
    date_of_birth DATE,
    registration_date DATE DEFAULT CURRENT_DATE,
    status user_status NOT NULL DEFAULT 'active',
    dorm_id INTEGER REFERENCES dorms(dorm_id) ON DELETE RESTRICT,
    UNIQUE (user_id, dorm_id)
);

CREATE TABLE rooms (
    room_id SERIAL PRIMARY KEY,
    dorm_id INTEGER NOT NULL REFERENCES dorms(dorm_id) ON DELETE RESTRICT,
    room_number VARCHAR(10) NOT NULL
        CHECK (room_number = trim(room_number) AND room_number <> ''),
    floor INTEGER,
    UNIQUE (dorm_id, room_number)
);

CREATE TABLE students (
    student_id SERIAL PRIMARY KEY,
    enrollment_year INTEGER,
    room_id INTEGER REFERENCES rooms(room_id) ON DELETE RESTRICT,
    status student_status NOT NULL DEFAULT 'enrolled',
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE RESTRICT
);

CREATE TABLE dorm_admins (
    admin_id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(user_id) ON DELETE RESTRICT
);

CREATE TABLE parking_slots (
    parking_slot_id SERIAL PRIMARY KEY,
    dorm_id INTEGER NOT NULL REFERENCES dorms(dorm_id) ON DELETE RESTRICT,
    user_id INTEGER UNIQUE,
    slot_number VARCHAR(10) NOT NULL
        CHECK (slot_number = trim(slot_number) AND slot_number <> ''),
    UNIQUE (dorm_id, slot_number),
    CONSTRAINT fk_parking_user_same_dorm
        FOREIGN KEY (user_id, dorm_id) REFERENCES users(user_id, dorm_id)
        ON DELETE SET NULL (user_id)
);

CREATE TABLE courses (
    course_id SERIAL PRIMARY KEY,
    department_id INTEGER NOT NULL REFERENCES departments(department_id) ON DELETE RESTRICT,
    course_title VARCHAR(100) NOT NULL
        CHECK (course_title = trim(course_title) AND course_title <> '')
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    course_id INTEGER NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,
    enrollment_date DATE DEFAULT CURRENT_DATE,
    grade NUMERIC,
    UNIQUE (student_id, course_id)
);

CREATE TABLE companies (
    company_id SERIAL PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL UNIQUE
        CHECK (company_name = trim(company_name) AND company_name <> '')
);

CREATE TABLE vacancies (
    vacancy_id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL REFERENCES companies(company_id) ON DELETE RESTRICT,
    job_name VARCHAR(100) NOT NULL
        CHECK (job_name = trim(job_name) AND job_name <> '')
);

CREATE TABLE applications (
    application_id SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,
    vacancy_id INTEGER NOT NULL REFERENCES vacancies(vacancy_id) ON DELETE CASCADE,
    application_date DATE DEFAULT CURRENT_DATE,
    status application_status NOT NULL DEFAULT 'submitted',
    UNIQUE (student_id, vacancy_id)
);
