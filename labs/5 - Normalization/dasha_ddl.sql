-- Лабораторна робота 5: нормалізація (частина Даші)
-- Автор: Даша
-- Ненормалізована таблиця screenings_flat -> таблиці в 3НФ:
--   genres, movies, movie_genres, halls, screenings
--
-- Скрипт працює в окремій схемі lab5_dasha, щоб не зачіпати робочі таблиці
-- з лабораторних 2-4 (схема public). Його можна запускати повторно.

DROP SCHEMA IF EXISTS lab5_dasha CASCADE;
CREATE SCHEMA lab5_dasha;
SET search_path TO lab5_dasha;


-- =========================================================
-- 1. Початкова (ненормалізована) таблиця
-- =========================================================
-- Усе про сеанс в одній таблиці; жанри фільму записані списком через кому.

CREATE TABLE screenings_flat (
    screening_id INTEGER PRIMARY KEY,
    start_time   TIMESTAMP NOT NULL,
    base_price   NUMERIC(8, 2) NOT NULL,
    movie_title  VARCHAR(200) NOT NULL,
    duration_min INTEGER NOT NULL,
    age_rating   VARCHAR(3) NOT NULL,
    genres       VARCHAR(200) NOT NULL,   -- кілька значень в одній клітинці: порушення 1НФ
    hall_name    VARCHAR(50) NOT NULL,
    hall_type    VARCHAR(20) NOT NULL
);

INSERT INTO screenings_flat VALUES
(1, '2026-12-15 10:00', 150.00, 'Інтерстеллар',  169, '12+', 'Фантастика, Пригоди', 'Зал 1',    'standard'),
(2, '2026-12-15 14:00', 160.00, 'Початок',       148, '12+', 'Фантастика, Драма',   'Зал 1',    'standard'),
(3, '2026-12-15 11:00', 180.00, '1+1',           112, '16+', 'Комедія, Драма',      'Зал IMAX', 'imax'),
(4, '2026-12-15 15:00', 140.00, 'Таємниця Коко', 105, '0+',  'Пригоди, Анімація',   'Зал IMAX', 'imax'),
(5, '2026-12-16 18:00', 250.00, 'Інтерстеллар',  169, '12+', 'Фантастика, Пригоди', 'VIP-зал',  'vip');

SELECT * FROM screenings_flat ORDER BY screening_id;


-- =========================================================
-- 2. Нові таблиці (3НФ) і перенесення в них даних
-- =========================================================

-- Довідник жанрів: кожен жанр один раз (атомарні значення замість списку)
CREATE TABLE genres (
    genre_id SERIAL PRIMARY KEY,
    name     VARCHAR(50) NOT NULL UNIQUE
);

INSERT INTO genres (name)
SELECT DISTINCT trim(g)
FROM screenings_flat, unnest(string_to_array(genres, ',')) AS g
ORDER BY 1;

-- Фільми: duration_min і age_rating залежать від фільму, а не від сеансу
CREATE TABLE movies (
    movie_id     SERIAL PRIMARY KEY,
    title        VARCHAR(200) NOT NULL,
    duration_min INTEGER NOT NULL CHECK (duration_min BETWEEN 30 AND 300),
    age_rating   VARCHAR(3) NOT NULL CHECK (age_rating IN ('0+', '6+', '12+', '16+', '18+'))
);

INSERT INTO movies (title, duration_min, age_rating)
SELECT DISTINCT movie_title, duration_min, age_rating
FROM screenings_flat
ORDER BY movie_title;

-- Зв'язок фільм-жанр (M:N): один рядок на кожну пару
CREATE TABLE movie_genres (
    movie_id INTEGER NOT NULL REFERENCES movies (movie_id) ON DELETE CASCADE,
    genre_id INTEGER NOT NULL REFERENCES genres (genre_id) ON DELETE CASCADE,
    PRIMARY KEY (movie_id, genre_id)
);

INSERT INTO movie_genres (movie_id, genre_id)
SELECT DISTINCT m.movie_id, gr.genre_id
FROM screenings_flat f
CROSS JOIN LATERAL unnest(string_to_array(f.genres, ',')) AS g(name)
JOIN movies m  ON m.title = f.movie_title
JOIN genres gr ON gr.name = trim(g.name);

-- Зали: hall_type залежить від залу, а не від сеансу
CREATE TABLE halls (
    hall_id   SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL UNIQUE,
    hall_type VARCHAR(20) NOT NULL DEFAULT 'standard'
              CHECK (hall_type IN ('standard', 'imax', 'vip'))
);

INSERT INTO halls (name, hall_type)
SELECT DISTINCT hall_name, hall_type
FROM screenings_flat
ORDER BY hall_name;


-- =========================================================
-- 3. Перетворення screenings_flat на screenings (ALTER TABLE)
-- =========================================================

-- 3.1. Додаємо зовнішні ключі замість текстових назв
ALTER TABLE screenings_flat
    ADD COLUMN movie_id INTEGER,
    ADD COLUMN hall_id  INTEGER;

UPDATE screenings_flat f
SET movie_id = m.movie_id
FROM movies m
WHERE m.title = f.movie_title;

UPDATE screenings_flat f
SET hall_id = h.hall_id
FROM halls h
WHERE h.name = f.hall_name;

-- 3.2. Видаляємо стовпці, які тепер зберігаються в movies, movie_genres і halls
ALTER TABLE screenings_flat
    DROP COLUMN movie_title,
    DROP COLUMN duration_min,
    DROP COLUMN age_rating,
    DROP COLUMN genres,
    DROP COLUMN hall_name,
    DROP COLUMN hall_type;

-- 3.3. Додаємо обмеження
ALTER TABLE screenings_flat
    ALTER COLUMN movie_id SET NOT NULL,
    ALTER COLUMN hall_id  SET NOT NULL,
    ADD CONSTRAINT fk_screenings_movie FOREIGN KEY (movie_id) REFERENCES movies (movie_id),
    ADD CONSTRAINT fk_screenings_hall  FOREIGN KEY (hall_id)  REFERENCES halls (hall_id),
    ADD CONSTRAINT chk_base_price CHECK (base_price > 0),
    ADD CONSTRAINT uq_hall_start UNIQUE (hall_id, start_time);

-- 3.4. Перейменовуємо таблицю
ALTER TABLE screenings_flat RENAME TO screenings;
ALTER TABLE screenings RENAME CONSTRAINT screenings_flat_pkey TO screenings_pkey;


-- =========================================================
-- 4. Перевірка
-- =========================================================

-- Кожна таблиця окремо
SELECT * FROM genres       ORDER BY genre_id;
SELECT * FROM movies       ORDER BY movie_id;
SELECT * FROM movie_genres ORDER BY movie_id, genre_id;
SELECT * FROM halls        ORDER BY hall_id;
SELECT * FROM screenings   ORDER BY screening_id;

-- З'єднання нових таблиць повертає ту саму інформацію, що була в screenings_flat:
-- декомпозиція без втрат
SELECT sc.screening_id, sc.start_time, sc.base_price,
       m.title AS movie_title, m.duration_min, m.age_rating,
       string_agg(g.name, ', ' ORDER BY g.name) AS genres,
       h.name AS hall_name, h.hall_type
FROM screenings sc
JOIN movies m        ON m.movie_id  = sc.movie_id
JOIN halls  h        ON h.hall_id   = sc.hall_id
JOIN movie_genres mg ON mg.movie_id = m.movie_id
JOIN genres g        ON g.genre_id  = mg.genre_id
GROUP BY sc.screening_id, sc.start_time, sc.base_price,
         m.title, m.duration_min, m.age_rating, h.name, h.hall_type
ORDER BY sc.screening_id;

-- Обмеження працюють: сеанс з неіснуючим фільмом не вставиться
-- (розкоментуйте, щоб побачити помилку foreign key):
-- INSERT INTO screenings (screening_id, start_time, base_price, movie_id, hall_id)
-- VALUES (6, '2026-12-17 19:00', 200, 999, 1);

RESET search_path;
