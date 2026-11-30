-- АГРЕГАЦІЙНІ ФУНКЦІЇ

-- 1.1 Загальна статистика по всіх тайтлах у базі
SELECT 
    COUNT(*) AS total_titles,
    ROUND(AVG(score), 2) AS avg_score,
    MIN(score) AS min_score,
    MAX(score) AS max_score
FROM MediaItem;

-- 1.2 Кількість записів за кожним статусом перегляду
SELECT 
    user_status,
    COUNT(*) AS status_count
FROM UserMediaStats
GROUP BY user_status
ORDER BY status_count DESC;

-- 1.3 Користувачі, у яких в списку більше 1 тайтла, та їхня середня оцінка
SELECT 
    user_id,
    COUNT(*) AS titles_in_list,
    ROUND(AVG(user_score), 2) AS avg_user_score
FROM UserMediaStats
GROUP BY user_id
HAVING COUNT(*) > 1;

-- 1.4 Кількість тайтлів і середній рейтинг по кожному жанру
SELECT 
    g.genre_name,
    COUNT(mg.title_id) AS titles_count,
    ROUND(AVG(m.score), 2) AS avg_genre_score
FROM Genre g
JOIN MediaGenre mg ON g.genre_id = mg.genre_id
JOIN MediaItem m ON mg.title_id = m.title_id
GROUP BY g.genre_name
ORDER BY avg_genre_score DESC;

-- РІЗНІ ТИПИ JOIN

-- 2.1 INNER JOIN: зв'язка тайтл - персонаж - сейю
SELECT 
    m.title_name,
    c.character_name,
    p.full_name AS voice_actor
FROM MediaCharacters mc
INNER JOIN MediaItem m ON mc.title_id = m.title_id
INNER JOIN Characters c ON mc.character_id = c.character_id
INNER JOIN Person p ON mc.person_id = p.person_id;

-- 2.2 LEFT JOIN: усі користувачі та їхні статуси перегляду включно з тими, у кого порожній список
SELECT 
    u.user_name,
    ums.title_id,
    ums.user_status,
    ums.user_score
FROM UserData u
LEFT JOIN UserMediaStats ums ON u.user_id = ums.user_id
ORDER BY u.user_id;

-- 2.3 RIGHT JOIN: усі тайтли з бази та оцінки користувачів, навіть якщо тайтл ще ніхто не додав у список
SELECT 
    m.title_name,
    ums.user_id,
    ums.user_status,
    ums.user_score
FROM UserMediaStats ums
RIGHT JOIN MediaItem m ON ums.title_id = m.title_id
ORDER BY m.title_id;

-- ПІДЗАПИТИ В WHERE, SELECT ТА HAVING

-- 3.1 Тайтли, рейтинг яких вищий за середній рейтинг по всій базі
SELECT title_name, score
FROM MediaItem
WHERE score > (SELECT AVG(score) FROM MediaItem)
ORDER BY score DESC;

-- 3.2 Ім'я кожного користувача та кількість тайтлів у його списку
SELECT 
    u.user_name,
    (SELECT COUNT(*) FROM UserMediaStats ums WHERE ums.user_id = u.user_id) AS titles_count
FROM UserData u
ORDER BY titles_count DESC;

-- 3.3 Користувачі, чия середня оцінка вища за загальну середню
SELECT 
    user_id,
    ROUND(AVG(user_score), 2) AS avg_user_score
FROM UserMediaStats
GROUP BY user_id
HAVING AVG(user_score) > (SELECT AVG(user_score) FROM UserMediaStats);