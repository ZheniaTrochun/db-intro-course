-- S1. підзапит у WHERE (IN): клієнти, які ще нічого не купували
SELECT full_name, phone
FROM client
WHERE client_id NOT IN (SELECT s.client_id
                        FROM gaming_session s
                        JOIN session_product sp ON sp.session_id = s.session_id);

-- S2. підзапит у WHERE (одне значення): тарифи дорожчі за середню ціну
SELECT name, price_per_hour
FROM tariff
WHERE price_per_hour > (SELECT AVG(price_per_hour) FROM tariff)
ORDER BY price_per_hour DESC;

-- S3. підзапит у SELECT: кількість сеансів кожного клієнта
SELECT c.full_name,
       (SELECT COUNT(*)
        FROM gaming_session s
        WHERE s.client_id = c.client_id) AS sessions_count
FROM client c
ORDER BY sessions_count DESC, c.full_name;

-- S4. підзапит у HAVING: категорії товарів із середньою ціною вище загальної середньої
SELECT category, ROUND(AVG(price), 2) AS avg_price
FROM product
GROUP BY category
HAVING AVG(price) > (SELECT AVG(price) FROM product);

-- S5. підзапит у FROM: середня кількість ігор на комп'ютер
SELECT ROUND(AVG(games_count), 2) AS avg_games_per_computer
FROM (SELECT computer_id, COUNT(*) AS games_count
      FROM computer_game
      GROUP BY computer_id) t;
