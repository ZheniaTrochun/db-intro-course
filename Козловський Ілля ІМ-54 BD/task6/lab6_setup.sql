DROP TABLE IF EXISTS _prisma_migrations, review, payment, rental, copy, film_director, director, film_genre, genre, film, studio, customer;
DROP TYPE IF EXISTS copy_format, copy_status, payment_type, payment_method;

CREATE TYPE copy_format    AS ENUM ('DVD', 'Blu-ray');
CREATE TYPE copy_status    AS ENUM ('у роботі', 'пошкоджена', 'списана');
CREATE TYPE payment_type   AS ENUM ('прокат', 'штраф');
CREATE TYPE payment_method AS ENUM ('готівка', 'картка');

CREATE TABLE customer (
    customer_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    phone         CHAR(13) NOT NULL UNIQUE CHECK (phone ~ '^\+380[0-9]{9}$'),
    email         VARCHAR(100) UNIQUE,
    registered_at TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE studio (
    studio_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name      VARCHAR(100) NOT NULL UNIQUE,
    country   VARCHAR(50) NOT NULL
);

CREATE TABLE film (
    film_id      INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year BETWEEN 1888 AND 2100),
    duration_min SMALLINT NOT NULL CHECK (duration_min > 0),
    age_rating   SMALLINT NOT NULL DEFAULT 0 CHECK (age_rating BETWEEN 0 AND 18),
    daily_rate   NUMERIC(8,2) NOT NULL CHECK (daily_rate > 0),
    studio_id    INTEGER NOT NULL REFERENCES studio(studio_id)
);

CREATE TABLE director (
    director_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name   VARCHAR(100) NOT NULL UNIQUE,
    birth_year  SMALLINT NOT NULL CHECK (birth_year BETWEEN 1800 AND 2100)
);

CREATE TABLE film_director (
    film_id     INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    director_id INTEGER NOT NULL REFERENCES director(director_id),
    PRIMARY KEY (film_id, director_id)
);

CREATE TABLE genre (
    genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE film_genre (
    film_id  INTEGER NOT NULL REFERENCES film(film_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genre(genre_id),
    PRIMARY KEY (film_id, genre_id)
);

CREATE TABLE copy (
    copy_id          INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    film_id          INTEGER NOT NULL REFERENCES film(film_id),
    inventory_number VARCHAR(20) NOT NULL UNIQUE,
    format           copy_format NOT NULL,
    status           copy_status NOT NULL DEFAULT 'у роботі'
);

CREATE TABLE rental (
    rental_id   INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customer(customer_id),
    copy_id     INTEGER NOT NULL REFERENCES copy(copy_id),
    rented_at   TIMESTAMP NOT NULL DEFAULT now(),
    due_at      TIMESTAMP NOT NULL,
    returned_at TIMESTAMP,
    daily_rate  NUMERIC(8,2) NOT NULL CHECK (daily_rate > 0),
    CONSTRAINT rental_due_after_rented CHECK (due_at > rented_at),
    CONSTRAINT rental_returned_after_rented CHECK (returned_at >= rented_at)
);

CREATE UNIQUE INDEX rental_one_open_per_copy ON rental (copy_id) WHERE returned_at IS NULL;

CREATE TABLE payment (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rental_id  INTEGER NOT NULL REFERENCES rental(rental_id),
    amount     NUMERIC(8,2) NOT NULL CHECK (amount > 0),
    type       payment_type NOT NULL DEFAULT 'прокат',
    method     payment_method NOT NULL,
    paid_at    TIMESTAMP NOT NULL DEFAULT now()
);

INSERT INTO customer (first_name, last_name, phone, email, registered_at) VALUES
    ('Олена',  'Мельник',   '+380000000001', 'olena@example.com',  '2026-11-18 12:00'),
    ('Андрій', 'Коваль',    '+380000000002', 'andrii@example.com', '2026-11-20 15:30'),
    ('Марія',  'Шевчук',    '+380000000003', NULL,                 '2026-12-01 10:15'),
    ('Тарас',  'Бондар',    '+380000000004', 'taras@example.com',  '2026-12-03 18:40'),
    ('Ірина',  'Ткаченко',  '+380000000005', NULL,                 '2026-12-10 11:05'),
    ('Павло',  'Кравченко', '+380000000006', 'pavlo@example.com',  '2026-12-16 16:20');

INSERT INTO studio (name, country) VALUES
    ('Warner Bros.', 'США'),
    ('Paramount Pictures', 'США'),
    ('DreamWorks Animation', 'США'),
    ('Кіностудія ім. Довженка', 'Україна'),
    ('20th Century Fox', 'США'),
    ('Legendary Pictures', 'США');

INSERT INTO film (title, release_year, duration_min, age_rating, daily_rate, studio_id) VALUES
    ('Матриця',               1999, 136, 16, 40.00, 1),
    ('Початок',               2010, 148, 12, 45.00, 1),
    ('Інтерстеллар',          2014, 169, 12, 50.00, 2),
    ('Шрек',                  2001,  90,  0, 30.00, 3),
    ('Тіні забутих предків',  1965,  97, 12, 35.00, 4),
    ('Титанік',               1997, 194, 12, 40.00, 5),
    ('Дюна',                  2021, 155, 12, 60.00, 6);

INSERT INTO director (full_name, birth_year) VALUES
    ('Лана Вачовскі', 1965),
    ('Ліллі Вачовскі', 1967),
    ('Крістофер Нолан', 1970),
    ('Вікі Дженсон', 1960),
    ('Ендрю Адамсон', 1966),
    ('Сергій Параджанов', 1924),
    ('Джеймс Кемерон', 1954),
    ('Дені Вільнев', 1967);

INSERT INTO film_director (film_id, director_id) VALUES
    (1, 1), (1, 2),
    (2, 3),
    (3, 3),
    (4, 4), (4, 5),
    (5, 6),
    (6, 7),
    (7, 8);

INSERT INTO genre (name) VALUES
    ('Фантастика'),
    ('Бойовик'),
    ('Драма'),
    ('Комедія'),
    ('Мультфільм'),
    ('Пригоди');

INSERT INTO film_genre (film_id, genre_id) VALUES
    (1, 1), (1, 2),
    (2, 1), (2, 2),
    (3, 1), (3, 3),
    (4, 4), (4, 5), (4, 6),
    (5, 3),
    (6, 3),
    (7, 1), (7, 6);

INSERT INTO copy (film_id, inventory_number, format, status) VALUES
    (1, 'INV-001', 'DVD',     'у роботі'),
    (1, 'INV-002', 'Blu-ray', 'у роботі'),
    (2, 'INV-003', 'Blu-ray', 'у роботі'),
    (3, 'INV-004', 'Blu-ray', 'у роботі'),
    (3, 'INV-005', 'DVD',     'пошкоджена'),
    (4, 'INV-006', 'DVD',     'у роботі'),
    (4, 'INV-007', 'DVD',     'списана'),
    (5, 'INV-008', 'DVD',     'у роботі'),
    (6, 'INV-009', 'Blu-ray', 'у роботі');

INSERT INTO rental (customer_id, copy_id, rented_at, due_at, returned_at, daily_rate) VALUES
    (1, 1, '2026-11-20 14:00', '2026-11-22 14:00', '2026-11-22 12:30', 35.00),
    (2, 4, '2026-11-25 17:00', '2026-11-28 17:00', '2026-11-27 19:10', 50.00),
    (1, 6, '2026-12-01 13:00', '2026-12-03 13:00', '2026-12-06 12:00', 30.00),
    (3, 9, '2026-12-05 16:00', '2026-12-08 16:00', '2026-12-08 15:20', 40.00),
    (4, 1, '2026-12-07 12:00', '2026-12-09 12:00', '2026-12-09 11:45', 40.00),
    (2, 8, '2026-12-08 18:00', '2026-12-10 18:00', NULL,               35.00),
    (3, 2, '2026-12-15 15:00', '2026-12-18 15:00', NULL,               40.00),
    (5, 3, '2026-12-16 11:00', '2026-12-19 11:00', NULL,               45.00);

INSERT INTO payment (rental_id, amount, type, method, paid_at) VALUES
    (1,  70.00, 'прокат', 'готівка', '2026-11-20 14:00'),
    (2, 150.00, 'прокат', 'картка',  '2026-11-25 17:00'),
    (3,  60.00, 'прокат', 'картка',  '2026-12-01 13:00'),
    (3,  90.00, 'штраф',  'готівка', '2026-12-06 12:00'),
    (4, 120.00, 'прокат', 'картка',  '2026-12-05 16:00'),
    (5,  80.00, 'прокат', 'готівка', '2026-12-07 12:00'),
    (6,  70.00, 'прокат', 'картка',  '2026-12-08 18:00');
