-- ============================================================================
-- Лабораторна робота №5: Нормалізація бази даних (до 3NF / BCNF)
-- Предметна область: Кіноплатформа (каталог фільмів, рейтинги, статуси перегляду)
-- Студент: Зазуля В.І., група ІМ-55
-- ============================================================================

-- ============================================================================
-- 1. ВИДАЛЕННЯ СТАРИХ ТАБЛИЦЬ (У ПОРЯДКУ ЗАЛЕЖНОСТЕЙ FK)
-- ============================================================================

DROP TABLE IF EXISTS movie_person CASCADE;
DROP TABLE IF EXISTS movie_director CASCADE;
DROP TABLE IF EXISTS movie_actor CASCADE;
DROP TABLE IF EXISTS movie_genre CASCADE;
DROP TABLE IF EXISTS user_movie_status CASCADE;
DROP TABLE IF EXISTS rating CASCADE;
DROP TABLE IF EXISTS watch_status CASCADE;
DROP TABLE IF EXISTS credit_role CASCADE;
DROP TABLE IF EXISTS person CASCADE;
DROP TABLE IF EXISTS genre CASCADE;
DROP TABLE IF EXISTS movie CASCADE;
DROP TABLE IF EXISTS "user" CASCADE;


-- ============================================================================
-- 2. СТВОРЕННЯ НОРМАЛІЗОВАНИХ ТАБЛИЦЬ (3NF / BCNF)
-- ============================================================================

-- 2.1. Користувачі (3NF / BCNF)
CREATE TABLE "user" (
    user_id UUID PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    registration_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 2.2. Фільми (3NF / BCNF)
CREATE TABLE movie (
    movie_id UUID PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    release_year SMALLINT NOT NULL CHECK (release_year >= 1888),
    duration_minutes SMALLINT CHECK (duration_minutes > 0),
    synopsis TEXT,
    poster_url VARCHAR(512)
);

-- 2.3. Словник жанрів (3NF / BCNF)
CREATE TABLE genre (
    genre_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- 2.4. Персоналії (1NF -> 3NF: full_name розбито на атомарні first_name та last_name)
CREATE TABLE person (
    person_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name VARCHAR(120) NOT NULL,
    last_name VARCHAR(120) NOT NULL
);

-- 2.5. Довідник ролей у кіновиробництві (нова таблиця для усунення дублювання
--      структури movie_director / movie_actor та розширюваності ролей)
CREATE TABLE credit_role (
    role_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

-- 2.6. Довідник статусів перегляду (3NF: винесено повторювані строкові статуси
--      та їхні описи в окрему таблицю для усунення транзитивних залежностей)
CREATE TABLE watch_status (
    watch_status_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    label VARCHAR(100) NOT NULL
);

-- 2.7. Оцінки користувачів (3NF / BCNF)
CREATE TABLE rating (
    rating_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES "user"(user_id) ON DELETE CASCADE,
    movie_id UUID NOT NULL REFERENCES movie(movie_id) ON DELETE CASCADE,
    score SMALLINT NOT NULL CHECK (score BETWEEN 1 AND 10),
    rated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_user_movie_rating UNIQUE (user_id, movie_id)
);

-- 2.8. Статуси перегляду фільмів користувачами (3NF: посилання на watch_status)
CREATE TABLE user_movie_status (
    status_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES "user"(user_id) ON DELETE CASCADE,
    movie_id UUID NOT NULL REFERENCES movie(movie_id) ON DELETE CASCADE,
    watch_status_id INT NOT NULL REFERENCES watch_status(watch_status_id) ON DELETE RESTRICT,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT unique_user_movie_status UNIQUE (user_id, movie_id)
);

-- 2.9. Зв'язок M:N: Фільми <-> Жанри (3NF / BCNF)
CREATE TABLE movie_genre (
    movie_id UUID NOT NULL REFERENCES movie(movie_id) ON DELETE CASCADE,
    genre_id INT NOT NULL REFERENCES genre(genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

-- 2.10. Уніфікований зв'язок M:N: Фільми <-> Персоналії <-> Ролі (3NF / BCNF)
--       Замінює дублюючі таблиці movie_director та movie_actor
CREATE TABLE movie_person (
    movie_id UUID NOT NULL REFERENCES movie(movie_id) ON DELETE CASCADE,
    person_id INT NOT NULL REFERENCES person(person_id) ON DELETE CASCADE,
    role_id INT NOT NULL REFERENCES credit_role(role_id) ON DELETE RESTRICT,
    PRIMARY KEY (movie_id, person_id, role_id)
);


-- ============================================================================
-- 3. ПЕРЕЗАВАНТАЖЕННЯ ЗРАЗКОВИХ ДАНИХ У НОРМАЛІЗОВАНУ СХЕМУ
-- ============================================================================

INSERT INTO "user" (user_id, username, email, password_hash) VALUES
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'ivan_dev', 'ivan@example.com', '$2y$10$hashample1'),
('b1eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'olena_k', 'olena@example.com', '$2y$10$hashample2'),
('c2eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'maksym_ua', 'maksym@example.com', '$2y$10$hashample3'),
('d3eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'anna_movie', 'anna@example.com', '$2y$10$hashample4'),
('e45ebc99-9c0b-4ef8-bb6d-6bb9bd380a55', 'serhii_cinema', 'serhii@example.com', '$2y$10$hashsample5');

INSERT INTO movie (movie_id, title, release_year, duration_minutes, synopsis, poster_url) VALUES
('f47ac10b-58cc-4372-a567-0e02b2c3d479', 'Inception', 2010, 148, 'A thief who steals corporate secrets through the use of dream-sharing technology.', 'https://example.com/inception.jpg'),
('e23bc10b-58cc-4372-a567-0e02b2c3d480', 'Interstellar', 2014, 169, 'A team of explorers travel through a wormhole in space to ensure humanity survival.', 'https://example.com/interstellar.jpg'),
('c34dc10b-58cc-4372-a567-0e02b2c3d481', 'The Matrix', 1999, 136, 'A computer hacker learns from mysterious rebels about the true nature of his reality.', 'https://example.com/matrix.jpg'),
('d45ec10b-58cc-4372-a567-0e02b2c3d482', 'Parasite', 2019, 132, 'Greed and class discrimination threaten the newly formed symbiotic relationship between two families.', 'https://example.com/parasite.jpg'),
('b56fc10b-58cc-4372-a567-0e02b2c3d483', 'Oppenheimer', 2023, 180, 'The story of American scientist J. Robert Oppenheimer and his role in the Manhattan Project.', 'https://example.com/oppenheimer.jpg');

INSERT INTO genre (name) VALUES
('Sci-Fi'),    -- 1
('Action'),    -- 2
('Drama'),     -- 3
('Thriller');  -- 4

INSERT INTO person (first_name, last_name) VALUES
('Christopher', 'Nolan'),       -- 1
('Lana', 'Wachowski'),          -- 2
('Joon Ho', 'Bong'),            -- 3
('Leonardo', 'DiCaprio'),       -- 4
('Keanu', 'Reeves'),            -- 5
('Matthew', 'McConaughey'),     -- 6
('Kang-ho', 'Song');            -- 7

INSERT INTO credit_role (name) VALUES
('DIRECTOR'),  -- 1
('ACTOR');     -- 2

INSERT INTO watch_status (code, label) VALUES
('WATCH_LATER', 'Подивитися пізніше'),  -- 1
('WATCHED', 'Переглянуто');             -- 2

INSERT INTO rating (user_id, movie_id, score) VALUES
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'f47ac10b-58cc-4372-a567-0e02b2c3d479', 10),
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'e23bc10b-58cc-4372-a567-0e02b2c3d480', 9),
('b1eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'c34dc10b-58cc-4372-a567-0e02b2c3d481', 10),
('c2eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'd45ec10b-58cc-4372-a567-0e02b2c3d482', 8),
('e45ebc99-9c0b-4ef8-bb6d-6bb9bd380a55', 'b56fc10b-58cc-4372-a567-0e02b2c3d483', 10);

INSERT INTO user_movie_status (user_id, movie_id, watch_status_id) VALUES
('a0eebc99-9c0b-4ef8-bb6d-6bb9bd380a11', 'd45ec10b-58cc-4372-a567-0e02b2c3d482', 1), -- WATCH_LATER
('b1eebc99-9c0b-4ef8-bb6d-6bb9bd380a22', 'f47ac10b-58cc-4372-a567-0e02b2c3d479', 2), -- WATCHED
('c2eebc99-9c0b-4ef8-bb6d-6bb9bd380a33', 'e23bc10b-58cc-4372-a567-0e02b2c3d480', 1), -- WATCH_LATER
('d3eebc99-9c0b-4ef8-bb6d-6bb9bd380a44', 'c34dc10b-58cc-4372-a567-0e02b2c3d481', 2), -- WATCHED
('e45ebc99-9c0b-4ef8-bb6d-6bb9bd380a55', 'b56fc10b-58cc-4372-a567-0e02b2c3d483', 2); -- WATCHED

INSERT INTO movie_genre (movie_id, genre_id) VALUES
('f47ac10b-58cc-4372-a567-0e02b2c3d479', 1), -- Inception: Sci-Fi
('f47ac10b-58cc-4372-a567-0e02b2c3d479', 2), -- Inception: Action
('e23bc10b-58cc-4372-a567-0e02b2c3d480', 1), -- Interstellar: Sci-Fi
('c34dc10b-58cc-4372-a567-0e02b2c3d481', 1), -- The Matrix: Sci-Fi
('b56fc10b-58cc-4372-a567-0e02b2c3d483', 3); -- Oppenheimer: Drama

INSERT INTO movie_person (movie_id, person_id, role_id) VALUES
-- Режисери (role_id = 1)
('f47ac10b-58cc-4372-a567-0e02b2c3d479', 1, 1), -- Christopher Nolan -> Inception
('e23bc10b-58cc-4372-a567-0e02b2c3d480', 1, 1), -- Christopher Nolan -> Interstellar
('b56fc10b-58cc-4372-a567-0e02b2c3d483', 1, 1), -- Christopher Nolan -> Oppenheimer
('c34dc10b-58cc-4372-a567-0e02b2c3d481', 2, 1), -- Lana Wachowski -> The Matrix
('d45ec10b-58cc-4372-a567-0e02b2c3d482', 3, 1), -- Joon Ho Bong -> Parasite
-- Актори (role_id = 2)
('f47ac10b-58cc-4372-a567-0e02b2c3d479', 4, 2), -- Leonardo DiCaprio -> Inception
('c34dc10b-58cc-4372-a567-0e02b2c3d481', 5, 2), -- Keanu Reeves -> The Matrix
('e23bc10b-58cc-4372-a567-0e02b2c3d480', 6, 2), -- Matthew McConaughey -> Interstellar
('d45ec10b-58cc-4372-a567-0e02b2c3d482', 7, 2); -- Kang-ho Song -> Parasite


-- ============================================================================
-- 4. ПЕРЕВІРОЧНІ ЗАПИТИ ПІСЛЯ НОРМАЛІЗАЦІЇ
-- ============================================================================

-- Перевірка 1: Фільми, персоналії та їхні ролі (уніфікована таблиця movie_person)
SELECT
    m.title,
    m.release_year,
    p.first_name || ' ' || p.last_name AS person_name,
    cr.name AS role_name
FROM movie m
JOIN movie_person mp ON m.movie_id = mp.movie_id
JOIN person p ON mp.person_id = p.person_id
JOIN credit_role cr ON mp.role_id = cr.role_id
ORDER BY m.title, cr.name, p.last_name;

-- Перевірка 2: Статуси перегляду користувачів із довідником watch_status
SELECT
    u.username,
    m.title,
    ws.code AS status_code,
    ws.label AS status_label,
    ums.updated_at
FROM user_movie_status ums
JOIN "user" u ON ums.user_id = u.user_id
JOIN movie m ON ums.movie_id = m.movie_id
JOIN watch_status ws ON ums.watch_status_id = ws.watch_status_id
ORDER BY u.username, m.title;
