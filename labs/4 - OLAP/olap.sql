-- лаба 4, olap запити по нашій шаурмі
-- база та сама шо в лабі 2 (create.sql + example_data.sql)
-- тут тільки селекти нічого не міняється, тому порядок не важливий

-- базова агрегація -------------------------------------------------------------------------------

-- 1. скільки видимих відгуків і яка в них середня, мін і макс оцінка
SELECT COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating,
    MIN(rating) AS min_rating,
    MAX(rating) AS max_rating
FROM review
WHERE status = 'visible';

-- 2. скільки всього показів і кліків по рекламі + загальний ctr в процентах
SELECT SUM(impressions) AS total_impressions,
    SUM(clicks) AS total_clicks,
    ROUND(100.0 * SUM(clicks) / SUM(impressions), 2) AS ctr_percent
FROM promotion_stat;

-- 3. ціни в меню (тільки то шо можна замовити): скільки позицій, мін макс і середня
SELECT COUNT(*) AS items_count,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price
FROM menu_item
WHERE is_available;

-- групування -------------------------------------------------------------------------------------

-- 4. скільки закладів в кожному статусі модерації
SELECT status,
    COUNT(*) AS venues_count
FROM venue
GROUP BY status
ORDER BY venues_count DESC, status;

-- 5. по кожному закладу кількість видимих відгуків і середня оцінка
SELECT venue_id,
    COUNT(*) AS reviews_count,
    ROUND(AVG(rating), 2) AS avg_rating
FROM review
WHERE status = 'visible'
GROUP BY venue_id
ORDER BY avg_rating DESC;

-- фільтр груп через having ----------------------------------------------------------------------

-- 6. заклади де більше одного видимого відгука
SELECT venue_id,
    COUNT(*) AS reviews_count
FROM review
WHERE status = 'visible'
GROUP BY venue_id
HAVING COUNT(*) > 1;

-- джоіни -----------------------------------------------------------------------------------------

-- 7. inner join: заклади разом з містом і областю
SELECT v.name AS venue,
    v.status,
    c.name AS city,
    c.region
FROM venue v
    INNER JOIN city c ON c.city_id = v.city_id
ORDER BY c.name, v.name;

-- 8. left join: заклади на які ще нема ні одного відгуку
SELECT v.venue_id,
    v.name AS venue,
    v.status
FROM venue v
    LEFT JOIN review r ON r.venue_id = v.venue_id
WHERE r.review_id IS NULL
ORDER BY v.venue_id;

-- 9. right join: скільки відгуків написав кожен юзер, навіть ті хто нічого не писав
SELECT u.display_name,
    u.role,
    COUNT(r.review_id) AS reviews_count
FROM review r
    RIGHT JOIN users u ON u.user_id = r.user_id
GROUP BY u.user_id, u.display_name, u.role
ORDER BY reviews_count DESC, u.user_id;

-- 10. cross join: скільки закладів кожного типу в кожному місті (нулі теж показує)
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

-- підзапити --------------------------------------------------------------------------------------

-- 11. підзапит в where: позиції меню які дорожчі за середню ціну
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

-- 12. підзапити в select: для кожного закладу сама дешева позиція і скільки відгуків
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

-- 13. підзапит в having: заклади в яких середня оцінка вища ніж середня по всім відгукам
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

-- агрегація по кількох таблицях ------------------------------------------------------------------

-- 14. рейтинг міст: скільки закладів, відгуків і яка середня оцінка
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

-- 15. наскільки норм працює реклама: заклад, місто, статус, покази кліки і ctr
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
