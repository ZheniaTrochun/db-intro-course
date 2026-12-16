-- Лабораторна робота 4: аналітичні запити (OLAP)
-- Автор: Даша
-- Частина: 3 запити з різними типами JOIN і 3 запити з підзапитами
-- Перед виконанням: база створена з lab-2/01_schema.sql і заповнена lab-2/02_seed.sql
-- Усі запити лише читають дані і нічого не змінюють.


-- =========================================================
-- JOIN
-- =========================================================

-- J1. INNER JOIN: повний розклад сеансів з назвою фільму і залу
SELECT sc.screening_id,
       m.title       AS movie,
       h.name        AS hall,
       h.hall_type,
       sc.start_time,
       sc.base_price
FROM screenings sc
INNER JOIN movies m ON m.movie_id = sc.movie_id
INNER JOIN halls  h ON h.hall_id  = sc.hall_id
ORDER BY sc.start_time;

-- J2. LEFT JOIN: усі фільми і кількість їхніх сеансів,
-- включно з фільмами, у яких сеансів немає (для них 0)
SELECT m.title,
       COUNT(sc.screening_id) AS screenings_count
FROM movies m
LEFT JOIN screenings sc ON sc.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY screenings_count DESC, m.title;

-- J3. CROSS JOIN: матриця "жанр x зал" - скільки сеансів кожного жанру
-- йде в кожному залі. CROSS JOIN дає всі комбінації жанрів і залів,
-- тому у звіті видно і нульові поєднання.
SELECT g.name AS genre,
       h.name AS hall,
       COUNT(sc.screening_id) AS screenings_count
FROM genres g
CROSS JOIN halls h
LEFT JOIN movie_genres mg ON mg.genre_id = g.genre_id
LEFT JOIN screenings  sc ON sc.movie_id = mg.movie_id
                        AND sc.hall_id  = h.hall_id
GROUP BY g.genre_id, g.name, h.hall_id, h.name
ORDER BY g.name, h.name;


-- =========================================================
-- Підзапити
-- =========================================================

-- Q1. Підзапит у WHERE: сеанси, базова ціна яких вища за середню ціну всіх сеансів
SELECT m.title,
       sc.start_time,
       sc.base_price,
       (SELECT ROUND(AVG(base_price), 2) FROM screenings) AS avg_price
FROM screenings sc
JOIN movies m ON m.movie_id = sc.movie_id
WHERE sc.base_price > (SELECT AVG(base_price) FROM screenings)
ORDER BY sc.base_price DESC;

-- Q2. Підзапити в SELECT: для кожного залу кількість місць, сеансів і проданих квитків
SELECT h.name AS hall,
       h.hall_type,
       (SELECT COUNT(*) FROM seats se WHERE se.hall_id = h.hall_id)       AS seats_count,
       (SELECT COUNT(*) FROM screenings sc WHERE sc.hall_id = h.hall_id)  AS screenings_count,
       (SELECT COUNT(*)
          FROM tickets t
          JOIN screenings sc ON sc.screening_id = t.screening_id
         WHERE sc.hall_id = h.hall_id)                                    AS tickets_sold
FROM halls h
ORDER BY h.hall_id;

-- Q3. Підзапит у HAVING: жанри, у яких фільмів більше, ніж у середньому на один жанр
SELECT g.name AS genre,
       COUNT(mg.movie_id) AS movies_count
FROM genres g
JOIN movie_genres mg ON mg.genre_id = g.genre_id
GROUP BY g.genre_id, g.name
HAVING COUNT(mg.movie_id) > (
    SELECT AVG(cnt)
    FROM (SELECT COUNT(*) AS cnt
          FROM movie_genres
          GROUP BY genre_id) AS per_genre
)
ORDER BY movies_count DESC, g.name;
