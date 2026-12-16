-- Лабораторна робота 3: маніпулювання даними (OLTP)
-- Автор: Даша
-- Таблиці: genres, movies, movie_genres, halls, seats, screenings
-- Перед виконанням: база створена з lab-2/01_schema.sql і заповнена lab-2/02_seed.sql
--
-- Правила, яких дотримуємось:
--   * кожен UPDATE і DELETE має WHERE;
--   * перед зміною робимо SELECT з тим самим WHERE, щоб побачити, що зміниться;
--   * зміни виконуємо в транзакції (BEGIN ... COMMIT) і перевіряємо результат SELECT-ом.


-- =========================================================
-- SELECT: отримання даних
-- =========================================================

-- S1. Розклад сеансів на 15 грудня 2026, від ранніх до пізніх
SELECT screening_id, movie_id, hall_id, start_time, base_price
FROM screenings
WHERE start_time >= '2026-12-15' AND start_time < '2026-12-16'
ORDER BY start_time;

-- S2. Фільми у прокаті з віковим рейтингом 12+ і старше
SELECT movie_id, title, age_rating
FROM movies
WHERE deleted_at IS NULL
  AND age_rating IN ('12+', '16+', '18+')
ORDER BY title;

-- S3. VIP-місця в залі IMAX (hall_id = 2)
SELECT seat_id, row_number, seat_number
FROM seats
WHERE hall_id = 2 AND seat_type = 'vip'
ORDER BY row_number, seat_number;

-- S4. Фільми, довші за 2 години, від найдовшого
SELECT title, duration_min
FROM movies
WHERE duration_min > 120
ORDER BY duration_min DESC;


-- =========================================================
-- INSERT: додавання даних
-- =========================================================

-- I1. Новий жанр "Жахи"
BEGIN;
INSERT INTO genres (name) VALUES ('Жахи');
SELECT genre_id, name FROM genres WHERE name = 'Жахи';
COMMIT;

-- I2. Новий фільм і його жанри (фантастика, пригоди).
-- Фільм і зв'язки з жанрами додаються в одній транзакції: або все, або нічого.
BEGIN;
INSERT INTO movies (title, description, duration_min, age_rating, release_date)
VALUES ('Дюна: Частина друга', 'Продовження історії Пола Атріда на планеті Арракіс.', 166, '12+', '2024-02-29');

INSERT INTO movie_genres (movie_id, genre_id)
SELECT m.movie_id, g.genre_id
FROM movies m, genres g
WHERE m.title = 'Дюна: Частина друга'
  AND g.name IN ('Фантастика', 'Пригоди');

SELECT m.title, g.name AS genre
FROM movie_genres mg
JOIN movies m ON m.movie_id = mg.movie_id
JOIN genres g ON g.genre_id = mg.genre_id
WHERE m.title = 'Дюна: Частина друга';
COMMIT;

-- I3. Новий сеанс "Дюни" в залі IMAX 17 грудня о 19:00
BEGIN;
INSERT INTO screenings (movie_id, hall_id, start_time, base_price)
SELECT movie_id, 2, '2026-12-17 19:00', 220.00
FROM movies
WHERE title = 'Дюна: Частина друга';

SELECT screening_id, movie_id, hall_id, start_time, base_price
FROM screenings
WHERE start_time = '2026-12-17 19:00' AND hall_id = 2;
COMMIT;


-- =========================================================
-- UPDATE: зміна даних
-- =========================================================

-- U1. Перенести сеанс "Дюни" з 19:00 на 20:30 і підняти ціну до 240
-- Спочатку дивимось, який рядок зміниться:
SELECT screening_id, start_time, base_price
FROM screenings
WHERE hall_id = 2 AND start_time = '2026-12-17 19:00';

BEGIN;
UPDATE screenings
SET start_time = '2026-12-17 20:30',
    base_price = 240.00
WHERE hall_id = 2 AND start_time = '2026-12-17 19:00';

SELECT screening_id, start_time, base_price
FROM screenings
WHERE hall_id = 2 AND start_time::date = '2026-12-17';
COMMIT;

-- U2. У VIP-залі (hall_id = 3) всі місця мають бути VIP:
-- переводимо ряди 1 і 2 з standard у vip
SELECT seat_id, row_number, seat_number, seat_type
FROM seats
WHERE hall_id = 3 AND seat_type = 'standard';

BEGIN;
UPDATE seats
SET seat_type = 'vip'
WHERE hall_id = 3 AND seat_type = 'standard';

SELECT seat_type, COUNT(*) AS seats
FROM seats
WHERE hall_id = 3
GROUP BY seat_type;
COMMIT;

-- U3. Демонстрація ROLLBACK: помилкове оновлення без WHERE підняло б ціну
-- ВСІХ сеансів удвічі. Перевіряємо результат і відкочуємо транзакцію.
BEGIN;
UPDATE screenings SET base_price = base_price * 2;
SELECT screening_id, base_price FROM screenings ORDER BY screening_id;
ROLLBACK;
-- після ROLLBACK ціни такі самі, як були:
SELECT screening_id, base_price FROM screenings ORDER BY screening_id;


-- =========================================================
-- DELETE: видалення даних
-- =========================================================

-- D1. Видалити сеанс "Дюни", на який ще не продано жодного квитка
SELECT s.screening_id, s.start_time
FROM screenings s
WHERE s.hall_id = 2 AND s.start_time = '2026-12-17 20:30'
  AND NOT EXISTS (SELECT 1 FROM tickets t WHERE t.screening_id = s.screening_id);

BEGIN;
DELETE FROM screenings s
WHERE s.hall_id = 2 AND s.start_time = '2026-12-17 20:30'
  AND NOT EXISTS (SELECT 1 FROM tickets t WHERE t.screening_id = s.screening_id);

SELECT COUNT(*) AS left_screenings
FROM screenings
WHERE start_time::date = '2026-12-17';
COMMIT;

-- D2. Видалити фільм "Дюна: Частина друга", у якого немає сеансів.
-- Його рядки в movie_genres видаляться автоматично (ON DELETE CASCADE).
SELECT movie_id, title FROM movies WHERE title = 'Дюна: Частина друга';
SELECT COUNT(*) AS genre_links FROM movie_genres;   -- до видалення

BEGIN;
DELETE FROM movies m
WHERE m.title = 'Дюна: Частина друга'
  AND NOT EXISTS (SELECT 1 FROM screenings s WHERE s.movie_id = m.movie_id);

SELECT COUNT(*) AS genre_links FROM movie_genres;   -- після: на 2 менше
COMMIT;

-- D3. Видалити жанр "Жахи", якщо до нього не прив'язано жодного фільму
SELECT g.genre_id, g.name
FROM genres g
WHERE g.name = 'Жахи'
  AND NOT EXISTS (SELECT 1 FROM movie_genres mg WHERE mg.genre_id = g.genre_id);

BEGIN;
DELETE FROM genres g
WHERE g.name = 'Жахи'
  AND NOT EXISTS (SELECT 1 FROM movie_genres mg WHERE mg.genre_id = g.genre_id);

SELECT genre_id, name FROM genres ORDER BY genre_id;
COMMIT;
