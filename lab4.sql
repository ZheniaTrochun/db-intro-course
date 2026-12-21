-- ============================================================================
-- Лабораторна робота №4: Аналітичні SQL-запити (OLAP)
-- Предметна область: Кіноплатформа (каталог фільмів, рейтинги, статуси перегляду)
-- Студент: Зазуля В.І., група ІМ-55
-- ============================================================================


-- ============================================================================
-- РОЗДІЛ 1. АГРЕГАЦІЙНІ ЗАПИТИ (COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING)
-- ============================================================================

-- Запит 1 (Базова агрегація):
-- Зведена статистика по каталогу фільмів (кількість, сумарна/середня/мін/макс
-- тривалість та діапазон років випуску).
SELECT
    COUNT(*) AS total_movies,
    SUM(duration_minutes) AS total_duration_minutes,
    ROUND(AVG(duration_minutes), 2) AS avg_duration_minutes,
    MIN(duration_minutes) AS min_duration_minutes,
    MAX(duration_minutes) AS max_duration_minutes,
    MIN(release_year) AS earliest_year,
    MAX(release_year) AS latest_year
FROM movie;


-- Запит 2 (GROUP BY):
-- Розподіл записів у списках перегляду користувачів за статусом ('WATCHED' / 'WATCH_LATER').
SELECT
    status,
    COUNT(*) AS records_count,
    COUNT(DISTINCT user_id) AS unique_users,
    COUNT(DISTINCT movie_id) AS unique_movies
FROM user_movie_status
GROUP BY status
ORDER BY records_count DESC;


-- Запит 3 (GROUP BY + HAVING + багатотаблична агрегація):
-- Фільми з високим середнім рейтингом (>= 9 балів) із зазначенням кількості оцінок,
-- середнього, мінімального та максимального балу.
SELECT
    m.title,
    COUNT(r.rating_id) AS ratings_count,
    ROUND(AVG(r.score), 2) AS avg_score,
    MIN(r.score) AS min_score,
    MAX(r.score) AS max_score
FROM movie m
JOIN rating r ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.score) >= 9
ORDER BY avg_score DESC, m.title;


-- Запит 4 (Багатотаблична агрегація + GROUP BY + HAVING):
-- Режисери, які мають щонайменше 2 фільми у каталозі, з підрахунком
-- сумарного та середнього хронометражу їхніх стрічок.
SELECT
    p.full_name AS director_name,
    COUNT(md.movie_id) AS movies_directed,
    SUM(m.duration_minutes) AS total_runtime_minutes,
    ROUND(AVG(m.duration_minutes), 1) AS avg_runtime_minutes
FROM person p
JOIN movie_director md ON p.person_id = md.person_id
JOIN movie m ON md.movie_id = m.movie_id
GROUP BY p.person_id, p.full_name
HAVING COUNT(md.movie_id) >= 2
ORDER BY movies_directed DESC, director_name;


-- ============================================================================
-- РОЗДІЛ 2. ЗАПИТИ З РІЗНИМИ ТИПАМИ JOIN
-- (INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL OUTER JOIN)
-- ============================================================================

-- Запит 5 (INNER JOIN):
-- Каталог фільмів, які мають призначений жанр і режисера (об'єднання 5 таблиць).
SELECT
    m.title,
    m.release_year,
    g.name AS genre_name,
    p.full_name AS director_name
FROM movie m
INNER JOIN movie_genre mg ON m.movie_id = mg.movie_id
INNER JOIN genre g ON mg.genre_id = g.genre_id
INNER JOIN movie_director md ON m.movie_id = md.movie_id
INNER JOIN person p ON md.person_id = p.person_id
ORDER BY m.release_year DESC, m.title, g.name;


-- Запит 6 (LEFT JOIN):
-- Активність усіх зареєстрованих користувачів щодо виставлення оцінок
-- (включно з користувачами, які ще не оцінили жодного фільму).
SELECT
    u.username,
    u.email,
    COUNT(r.rating_id) AS ratings_given,
    ROUND(AVG(r.score), 2) AS avg_given_score
FROM "user" u
LEFT JOIN rating r ON u.user_id = r.user_id
GROUP BY u.user_id, u.username, u.email
ORDER BY ratings_given DESC, u.username;


-- Запит 7 (RIGHT JOIN):
-- Повний перелік жанрів у довіднику та пов'язаних із ними фільмів
-- (включно з жанрами, до яких наразі не прив'язано жодної стрічки).
SELECT
    g.name AS genre_name,
    m.title AS movie_title,
    m.release_year
FROM movie m
INNER JOIN movie_genre mg ON m.movie_id = mg.movie_id
RIGHT JOIN genre g ON mg.genre_id = g.genre_id
ORDER BY g.name, m.title;


-- Запит 8 (FULL OUTER JOIN):
-- Зіставлення виставлених оцінок і статусів перегляду для кожної пари
-- (користувач, фільм): виявляє як оцінені фільми без статусу, так і
-- додані у список фільми без оцінки, а також повні збіги.
SELECT
    u.username,
    m.title,
    r.score,
    s.status
FROM rating r
FULL OUTER JOIN user_movie_status s
    ON r.user_id = s.user_id AND r.movie_id = s.movie_id
INNER JOIN "user" u ON u.user_id = COALESCE(r.user_id, s.user_id)
INNER JOIN movie m ON m.movie_id = COALESCE(r.movie_id, s.movie_id)
ORDER BY u.username, m.title;


-- ============================================================================
-- РОЗДІЛ 3. ЗАПИТИ З ПІДЗАПИТАМИ (WHERE, SELECT, HAVING)
-- ============================================================================

-- Запит 9 (Підзапит у WHERE):
-- Фільми, тривалість яких перевищує середній хронометраж по всьому каталогу.
SELECT
    title,
    release_year,
    duration_minutes
FROM movie
WHERE duration_minutes > (
    SELECT AVG(duration_minutes)
    FROM movie
)
ORDER BY duration_minutes DESC;


-- Запит 10 (Корельовані та скалярний підзапити у SELECT):
-- Порівняльна аналітика кожного фільму: кількість оцінок, середній бал стрічки
-- та загальний середній бал по всій платформі.
SELECT
    m.title,
    m.release_year,
    (
        SELECT COUNT(*)
        FROM rating r
        WHERE r.movie_id = m.movie_id
    ) AS ratings_count,
    (
        SELECT ROUND(AVG(r.score), 2)
        FROM rating r
        WHERE r.movie_id = m.movie_id
    ) AS movie_avg_score,
    (
        SELECT ROUND(AVG(score), 2)
        FROM rating
    ) AS platform_avg_score
FROM movie m
ORDER BY movie_avg_score DESC NULLS LAST, m.title;


-- Запит 11 (Підзапит у HAVING):
-- Користувачі, чия середня виставлена оцінка не нижча за середній рейтинг
-- усіх оцінок у базі даних.
SELECT
    u.username,
    COUNT(r.rating_id) AS total_ratings,
    ROUND(AVG(r.score), 2) AS user_avg_score
FROM "user" u
JOIN rating r ON u.user_id = r.user_id
GROUP BY u.user_id, u.username
HAVING AVG(r.score) >= (
    SELECT AVG(score)
    FROM rating
)
ORDER BY user_avg_score DESC, u.username;
