-- 1. Загальна кількість користувачів
SELECT COUNT(*) AS total_users
FROM users;

-- 2. Загальна кількість ігор
SELECT COUNT(*) AS total_games
FROM games;

-- 3. Середня ціна ігор
SELECT AVG(price) AS average_price
FROM games;

-- 4. Мінімальна та максимальна ціна ігор
SELECT MIN(price) AS min_price,
       MAX(price) AS max_price
FROM games;

-- 5. Загальна сума покупок
SELECT SUM(price) AS total_purchases
FROM purchases;

-- 6. Кількість ігор за кожним жанром
SELECT g.name AS genre,
       COUNT(gg.game_id) AS games_count
FROM genres g
LEFT JOIN game_genre gg ON g.genre_id = gg.genre_id
GROUP BY g.name
ORDER BY games_count DESC;

-- 7. Жанри, у яких є більше однієї гри
SELECT g.name AS genre,
       COUNT(gg.game_id) AS games_count
FROM genres g
LEFT JOIN game_genre gg ON g.genre_id = gg.genre_id
GROUP BY g.name
HAVING COUNT(gg.game_id) > 1;

-- 8. Список ігор та їхніх жанрів
SELECT games.title,
       genres.name AS genre
FROM games
INNER JOIN game_genre ON games.game_id = game_genre.game_id
INNER JOIN genres ON game_genre.genre_id = genres.genre_id
ORDER BY games.title;

-- 9. Усі користувачі та їхні покупки
SELECT u.nickname,
       p.purchase_id,
       p.price
FROM users u
LEFT JOIN purchases p ON u.user_id = p.user_id
ORDER BY u.nickname;

-- 10. Загальна сума покупок кожного користувача
SELECT u.nickname,
       COUNT(p.purchase_id) AS purchases_count,
       SUM(p.price) AS total_spent
FROM users u
INNER JOIN purchases p ON u.user_id = p.user_id
GROUP BY u.nickname
ORDER BY total_spent DESC;

-- 11. Усі покупки та відповідні користувачі
SELECT u.nickname,
       p.purchase_id,
       p.price
FROM users u
RIGHT JOIN purchases p ON u.user_id = p.user_id
ORDER BY p.purchase_id;

-- 12. Порівняння ціни кожної гри із середньою ціною
SELECT title,
       price,
       (SELECT AVG(price) FROM games) AS average_price
FROM games
ORDER BY price;

-- 13. Ігри, ціна яких вища за середню
SELECT title, price
FROM games
WHERE price > (SELECT AVG(price) FROM games)
ORDER BY price DESC;

-- 14. Жанри, середня ціна ігор яких вища за загальну середню ціну
SELECT gr.name AS genre,
       AVG(g.price) AS average_genre_price
FROM games g
INNER JOIN game_genre gg ON g.game_id = gg.game_id
INNER JOIN genres gr ON gg.genre_id = gr.genre_id
GROUP BY gr.name
HAVING AVG(g.price) > (SELECT AVG(price) FROM games)
ORDER BY average_genre_price DESC;