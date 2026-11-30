-- Lab 4 - VideoHub OLAP / analytical queries
-- Перед запуском рекомендовано виконати Lab2/queries.sql,
-- щоб база даних мала однаковий початковий стан.

-- 1. Агрегатні функції: COUNT, SUM, AVG, MIN, MAX
SELECT
    COUNT(*) AS video_count,
    SUM(duration_seconds) AS total_duration_seconds,
    ROUND(AVG(duration_seconds), 2) AS avg_duration_seconds,
    MIN(duration_seconds) AS min_duration_seconds,
    MAX(duration_seconds) AS max_duration_seconds
FROM videos;


-- 2. GROUP BY: статистика відео за рівнем видимості
SELECT
    visibility,
    COUNT(*) AS video_count,
    ROUND(AVG(duration_seconds), 2) AS avg_duration_seconds
FROM videos
GROUP BY visibility
ORDER BY video_count DESC, visibility;


-- 3. GROUP BY + HAVING: автори, які мають хоча б одне відео
SELECT
    u.user_id,
    u.username,
    COUNT(v.video_id) AS video_count,
    COALESCE(SUM(v.duration_seconds), 0) AS total_duration_seconds
FROM users u
JOIN videos v ON v.user_id = u.user_id
GROUP BY u.user_id, u.username
HAVING COUNT(v.video_id) >= 1
ORDER BY video_count DESC, u.username;


-- 4. INNER JOIN: відео разом з їх авторами
SELECT
    v.video_id,
    v.title,
    v.visibility,
    u.username AS author
FROM videos v
INNER JOIN users u ON u.user_id = v.user_id
ORDER BY u.username, v.title;


-- 5. LEFT JOIN: усі користувачі та кількість їх відео
SELECT
    u.user_id,
    u.username,
    COUNT(v.video_id) AS video_count
FROM users u
LEFT JOIN videos v ON v.user_id = u.user_id
GROUP BY u.user_id, u.username
ORDER BY video_count DESC, u.username;


-- 6. FULL OUTER JOIN: користувачі та їх підписки
SELECT
    u.username,
    s.subscription_id,
    s.channel_id
FROM users u
FULL OUTER JOIN subscriptions s
    ON u.user_id = s.subscriber_id
ORDER BY u.username NULLS LAST, s.subscription_id;


-- 7. CROSS JOIN: усі комбінації користувачів і типів видимості відео
SELECT
    u.username,
    vis.visibility
FROM users u
CROSS JOIN (
    SELECT DISTINCT visibility
    FROM videos
) AS vis
ORDER BY u.username, vis.visibility;


-- 8. Підзапит: відео, тривалість яких більша за середню
SELECT
    video_id,
    title,
    duration_seconds
FROM videos
WHERE duration_seconds > (
    SELECT AVG(duration_seconds)
    FROM videos
)
ORDER BY duration_seconds DESC;


-- 9. Підзапит: користувачі, які мають хоча б одну підписку
SELECT
    user_id,
    username,
    email
FROM users
WHERE user_id IN (
    SELECT subscriber_id
    FROM subscriptions
)
ORDER BY username;
