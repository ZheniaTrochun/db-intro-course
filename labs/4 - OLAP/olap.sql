-- Лабораторна робота 4: аналітичні SQL-запити (OLAP)
-- База: схема і дані лабораторної 2 (labs/2 - DDL/create.sql, example_data.sql).
-- Запити лише читають дані, тому їх можна виконувати в будь-якому порядку.

-- БАЗОВА АГРЕГАЦІЯ --------------------------------------------------------------------------------

-- 1. Загальна статистика видимих відгуків: кількість, середня, мінімальна й максимальна оцінка
SELECT COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating,
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating
FROM review
WHERE status = 'visible';

-- 2. Сумарні покази й кліки всіх рекламних кампаній та загальний CTR у відсотках
SELECT SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    ROUND(100.0 * SUM(clicks) / SUM(impressions), 2) AS ctr_percent
FROM promotion_stat;

-- 3. Ціни доступних позицій меню: кількість, найдешевша, найдорожча й середня ціна
SELECT COUNT(*) AS items_count,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price
FROM menu_item
WHERE is_available;

-- ГРУПУВАННЯ --------------------------------------------------------------------------------------

-- 4. Кількість закладів за статусом модерації
SELECT status,
    COUNT(*) AS venues_count
FROM venue
GROUP BY status
ORDER BY venues_count DESC, status;

-- 5. Кількість видимих відгуків і середня оцінка для кожного закладу
SELECT venue_id,
    COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating
FROM review
WHERE status = 'visible'
GROUP BY venue_id
ORDER BY avg_rating DESC;

-- ФІЛЬТРУВАННЯ ГРУП (HAVING) ----------------------------------------------------------------------

-- 6. Заклади, що мають більше одного видимого відгуку
SELECT venue_id,
    COUNT(*) AS reviews_count
FROM review
WHERE status = 'visible'
GROUP BY venue_id
HAVING COUNT(*) > 1;

-- JOIN --------------------------------------------------------------------------------------------

-- 7. INNER JOIN: заклади з назвою міста та області
SELECT v.name AS venue,
    v.status,
    c.name AS city,
    c.region
FROM venue v
    INNER JOIN city c ON c.city_id = v.city_id
ORDER BY c.name, v.name;

-- 8. LEFT JOIN: заклади, на які ще немає жодного відгуку
SELECT v.venue_id,
    v.name AS venue,
    v.status
FROM venue v
    LEFT JOIN review r ON r.venue_id = v.venue_id
WHERE r.review_id IS NULL
ORDER BY v.venue_id;

-- 9. RIGHT JOIN: скільки відгуків написав кожен користувач, включно з тими, хто не написав жодного
SELECT u.display_name,
    u.role,
    COUNT(r.review_id) AS reviews_count
FROM review r
    RIGHT JOIN users u ON u.user_id = r.user_id
GROUP BY u.user_id, u.display_name, u.role
ORDER BY reviews_count DESC, u.user_id;

-- 10. CROSS JOIN: скільки закладів кожного типу є в кожному місті, включно з нулями
SELECT c.name AS city,
    t.name AS venue_type,
    COUNT(v.venue_id) AS venues_count
FROM city c
    CROSS JOIN venue_type t
    LEFT JOIN venue_venue_type vt ON vt.venue_type_id = t.venue_type_id
    LEFT JOIN venue v ON v.venue_id = vt.venue_id
    AND v.city_id = c.city_id
GROUP BY c.name, t.name
ORDER BY c.name, t.name;

-- ПІДЗАПИТИ ---------------------------------------------------------------------------------------

-- 11. Підзапит у WHERE: доступні позиції меню, дорожчі за середню ціну доступних позицій
SELECT name,
    price
FROM menu_item
WHERE is_available
    AND price > (
        SELECT AVG(price)
        FROM menu_item
        WHERE is_available
    )
ORDER BY price DESC;

-- 12. Підзапити в SELECT: для кожного закладу найдешевша позиція меню та кількість видимих відгуків
SELECT v.name AS venue,
    (
        SELECT MIN(m.price)
        FROM menu_item m
        WHERE m.venue_id = v.venue_id
    ) AS cheapest_item,
    (
        SELECT COUNT(*)
        FROM review r
        WHERE r.venue_id = v.venue_id
            AND r.status = 'visible'
    ) AS visible_reviews
FROM venue v
ORDER BY v.venue_id;

-- 13. Підзапит у HAVING: заклади, середня оцінка яких вища за середню оцінку по всіх видимих відгуках
SELECT v.name AS venue,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM venue v
    JOIN review r ON r.venue_id = v.venue_id
WHERE r.status = 'visible'
GROUP BY v.venue_id, v.name
HAVING AVG(r.rating) > (
        SELECT AVG(rating)
        FROM review
        WHERE status = 'visible'
    );

-- БАГАТОТАБЛИЧНА АГРЕГАЦІЯ ------------------------------------------------------------------------

-- 14. Рейтинг міст: кількість закладів, видимих відгуків і середня оцінка
SELECT c.name AS city,
    COUNT(DISTINCT v.venue_id) AS venues_count,
    COUNT(r.review_id) AS visible_reviews,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM city c
    LEFT JOIN venue v ON v.city_id = c.city_id
    LEFT JOIN review r ON r.venue_id = v.venue_id
    AND r.status = 'visible'
GROUP BY c.city_id, c.name
ORDER BY avg_rating DESC NULLS LAST;

-- 15. Ефективність рекламних кампаній: заклад, місто, статус, покази, кліки та CTR
SELECT p.promotion_id,
    v.name AS venue,
    c.name AS city,
    p.status,
    COALESCE(SUM(s.impressions), 0) AS impressions,
    COALESCE(SUM(s.clicks), 0) AS clicks,
    ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2) AS ctr_percent
FROM promotion p
    JOIN venue v ON v.venue_id = p.venue_id
    JOIN city c ON c.city_id = v.city_id
    LEFT JOIN promotion_stat s ON s.promotion_id = p.promotion_id
GROUP BY p.promotion_id, v.name, c.name, p.status
ORDER BY ctr_percent DESC NULLS LAST;
