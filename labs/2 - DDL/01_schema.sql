-- Лабораторна робота 2: схема БД "Кінотеатр"
-- Автор: Даша
-- Виконується автоматично при першому запуску docker compose
-- (або вручну в pgAdmin -> Query Tool)

DROP TABLE IF EXISTS payments, tickets, bookings, customers,
                     screenings, seats, halls, movie_genres, movies, genres CASCADE;

-- =========================================================
-- Частина 1: каталог і розклад
-- =========================================================

CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE movies (
    movie_id     SERIAL PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    description  TEXT,
    duration_min INTEGER NOT NULL CHECK (duration_min BETWEEN 30 AND 300),
    age_rating   VARCHAR(3) NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+')),
    release_date DATE,
    deleted_at   TIMESTAMP          -- NULL = фільм у прокаті
);

CREATE TABLE movie_genres (
    movie_id INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

CREATE TABLE halls (
    hall_id   SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE,
    hall_type VARCHAR(20) NOT NULL DEFAULT 'standard'
              CHECK (hall_type IN ('standard', 'imax', 'vip'))
);

CREATE TABLE seats (
    seat_id     SERIAL PRIMARY KEY,
    hall_id     INTEGER NOT NULL REFERENCES halls (hall_id) ON DELETE CASCADE,
    row_number  INTEGER NOT NULL CHECK (row_number > 0),
    seat_number INTEGER NOT NULL CHECK (seat_number > 0),
    seat_type   VARCHAR(20) NOT NULL DEFAULT 'standard'
                CHECK (seat_type IN ('standard', 'vip')),
    CONSTRAINT uq_seat_position UNIQUE (hall_id, row_number, seat_number)
);

CREATE TABLE screenings (
    screening_id SERIAL PRIMARY KEY,
    movie_id     INTEGER NOT NULL REFERENCES movies (movie_id),
    hall_id      INTEGER NOT NULL REFERENCES halls (hall_id),
    start_time   TIMESTAMP NOT NULL,
    base_price   NUMERIC(8, 2) NOT NULL CHECK (base_price > 0),
    CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time)
);

-- =========================================================
-- Частина 2: клієнти і продажі
-- =========================================================

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE CHECK (email LIKE '%@%'),
    phone       VARCHAR(20),
    created_at  TIMESTAMP NOT NULL DEFAULT now()
);

CREATE TABLE bookings (
    booking_id  SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers (customer_id),
    status      VARCHAR(20) NOT NULL DEFAULT 'pending'
                CHECK (status IN ('pending', 'paid', 'cancelled')),
    created_at  TIMESTAMP NOT NULL DEFAULT now(),
    expires_at  TIMESTAMP NOT NULL,
    CONSTRAINT chk_expires_after_created CHECK (expires_at > created_at)
);

CREATE TABLE tickets (
    ticket_id    SERIAL PRIMARY KEY,
    booking_id   INTEGER NOT NULL REFERENCES bookings (booking_id) ON DELETE CASCADE,
    screening_id INTEGER NOT NULL REFERENCES screenings (screening_id),
    seat_id      INTEGER NOT NULL REFERENCES seats (seat_id),
    price        NUMERIC(8, 2) NOT NULL CHECK (price >= 0),
    CONSTRAINT uq_seat_per_screening UNIQUE (screening_id, seat_id)
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INTEGER NOT NULL UNIQUE REFERENCES bookings (booking_id),
    amount     NUMERIC(10, 2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20) NOT NULL
               CHECK (method IN ('card', 'cash', 'apple_pay', 'google_pay')),
    paid_at    TIMESTAMP NOT NULL DEFAULT now()
);
