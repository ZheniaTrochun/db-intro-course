-- 1. Загальна кількість ігор
SELECT COUNT(*) AS total_games
FROM games;

-- 2. Середня ціна всіх ігор
SELECT AVG(price) AS average_price
FROM games;

-- 3. Мінімальна та максимальна ціна ігор
SELECT
    MIN(price) AS minimum_price,
    MAX(price) AS maximum_price
FROM games;

-- 4. Загальна вартість усіх ігор
SELECT SUM(price) AS total_price
FROM games;

-- 5. Кількість ігор у кожному жанрі
SELECT
    g.name AS genre,
    COUNT(gg.game_id) AS games_count
FROM genres g
LEFT JOIN game_genres gg ON g.genre_id = gg.genre_id
GROUP BY g.name
ORDER BY games_count DESC;

-- 6. Жанри, які містять хоча б одну гру
SELECT
    g.name AS genre,
    COUNT(gg.game_id) AS games_count
FROM genres g
LEFT JOIN game_genres gg ON g.genre_id = gg.genre_id
GROUP BY g.name
HAVING COUNT(gg.game_id) > 0
ORDER BY games_count DESC;

-- 7. Ігри та відповідні їм жанри (INNER JOIN)
SELECT
    g.title AS game,
    ge.name AS genre
FROM games g
INNER JOIN game_genres gg ON g.game_id = gg.game_id
INNER JOIN genres ge ON gg.genre_id = ge.genre_id
ORDER BY g.title;

-- 8. Усі користувачі та їхні бібліотеки (LEFT JOIN)
SELECT
    u.nickname,
    l.library_id
FROM users u
LEFT JOIN libraries l ON u.user_id = l.user_id
ORDER BY u.nickname;

-- 9. Усі жанри та пов'язані з ними ігри (RIGHT JOIN)
SELECT
    ge.name AS genre,
    g.title AS game
FROM game_genres gg
RIGHT JOIN genres ge ON gg.genre_id = ge.genre_id
LEFT JOIN games g ON gg.game_id = g.game_id
ORDER BY ge.name;

-- 10. Ігри, ціна яких вища за середню (підзапит у WHERE)
SELECT title, price
FROM games
WHERE price > (
    SELECT AVG(price)
    FROM games
)
ORDER BY price DESC;

-- 11. Кількість ігор для кожного жанру (підзапит у SELECT)
SELECT
    ge.name AS genre,
    (
        SELECT COUNT(*)
        FROM game_genres gg
        WHERE gg.genre_id = ge.genre_id
    ) AS games_count
FROM genres ge
ORDER BY ge.name;

-- 12. Жанри з кількістю ігор не меншою за середню (підзапит у HAVING)
SELECT
    ge.name AS genre,
    COUNT(gg.game_id) AS games_count
FROM genres ge
INNER JOIN game_genres gg ON ge.genre_id = gg.genre_id
GROUP BY ge.genre_id, ge.name
HAVING COUNT(gg.game_id) >= (
    SELECT AVG(genre_count)
    FROM (
        SELECT COUNT(*) AS genre_count
        FROM game_genres
        GROUP BY genre_id
    ) AS genre_stats
)
ORDER BY ge.name;