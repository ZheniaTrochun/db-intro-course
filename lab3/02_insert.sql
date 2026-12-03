-- 1. новий клієнт
INSERT INTO client (full_name, phone, email, birth_date, registered_at)
VALUES ('Лисенко Марія Андріївна', '+380637778899', 'lysenko@example.com', '2002-09-09', '2026-12-03');

SELECT client_id, full_name, phone
FROM client
WHERE phone = '+380637778899';

-- 2. новий товар
INSERT INTO product (name, category, price, stock_quantity)
VALUES ('Чай холодний 0.5 л', 'Напої', 30.00, 35);

SELECT product_id, name, price, stock_quantity
FROM product
WHERE name = 'Чай холодний 0.5 л';

-- 3. нова гра
INSERT INTO game (title, genre, age_rating)
VALUES ('Valorant', 'Шутер', 16);

SELECT game_id, title, genre, age_rating
FROM game
WHERE title = 'Valorant';

-- 4. встановлюємо ігри на комп'ютери
INSERT INTO computer_game (computer_id, game_id, installed_at, version)
SELECT pc.computer_id, g.game_id, DATE '2026-12-03', '1.0.5'
FROM computer pc, game g
WHERE pc.inventory_number = 'PC-06' AND g.title = 'Counter-Strike 2';

INSERT INTO computer_game (computer_id, game_id, installed_at, version)
SELECT pc.computer_id, g.game_id, DATE '2026-12-03', '9.10'
FROM computer pc, game g
WHERE pc.inventory_number = 'PC-04' AND g.title = 'Valorant';

SELECT pc.inventory_number, g.title, cg.version
FROM computer_game cg
JOIN computer pc ON pc.computer_id = cg.computer_id
JOIN game g ON g.game_id = cg.game_id
WHERE cg.installed_at = '2026-12-03'
ORDER BY pc.inventory_number;

-- 5. відкриваємо сеанс і додаємо покупку (одна транзакція)
BEGIN;

INSERT INTO gaming_session (client_id, computer_id, tariff_id, started_at, hourly_price_at_start)
SELECT c.client_id, pc.computer_id, t.tariff_id, TIMESTAMP '2026-12-03 15:00:00', t.price_per_hour
FROM client c, computer pc, tariff t
WHERE c.phone = '+380637778899'
  AND pc.inventory_number = 'PC-01'
  AND t.zone_id = pc.zone_id
  AND t.name = 'Стандарт';

INSERT INTO session_product (session_id, product_id, quantity, price_at_sale)
SELECT s.session_id, p.product_id, 2, p.price
FROM gaming_session s
JOIN client c ON c.client_id = s.client_id
CROSS JOIN product p
WHERE c.phone = '+380637778899'
  AND s.ended_at IS NULL
  AND p.name = 'Кола 0.5 л';

COMMIT;

SELECT s.session_id, c.full_name, pc.inventory_number, t.name AS tariff,
       s.hourly_price_at_start, s.started_at
FROM gaming_session s
JOIN client c ON c.client_id = s.client_id
JOIN computer pc ON pc.computer_id = s.computer_id
JOIN tariff t ON t.tariff_id = s.tariff_id
WHERE c.phone = '+380637778899';

SELECT p.name, sp.quantity, sp.price_at_sale
FROM session_product sp
JOIN product p ON p.product_id = sp.product_id
JOIN gaming_session s ON s.session_id = sp.session_id
JOIN client c ON c.client_id = s.client_id
WHERE c.phone = '+380637778899';
